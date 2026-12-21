# AGENTS.md

## What this repo is

A self-managed **Argo CD GitOps** monorepo ("Argo CD Conductr") that deploys a
Kubernetes platform and its workloads following the **App-of-Apps** pattern. It
targets `kind` first, and vanilla Kubernetes. The change process starts on
localhost; experimentation and production must not conflict.

OpenShift (`crc`) is a secondary target. kind once served as the quick test bed
for an OpenShift production, but full cluster rebuild cycles there are/were
too slow, so OpenShift no longer drives decisions: build and verify on the
kind Hub, keep OpenShift-specific bits (`openshift-*` namespaces, OLM) working
where they already are, and do not add OpenShift-only work unless a Ticket
asks for it. The `openshift` Plan's Tickets wait on a human with a `crc`
cluster.

State is changed **declaratively**: edit manifests, commit, and let Argo CD
sync. Do not `kubectl apply` to mutate cluster state except during initial
bootstrap.

## Repository layout

- `envs/<env>/` — Argo CD bootstrap manifests only (root `Application` +
  `ApplicationSet`s). No component config lives here. An env names a
  **cluster class + bootstrap flavor**: `kind-olm` (kind, OLM-bootstrapped)
  and `kind-helm` (kind, helm-only — the hub). `vind-helm` is the
  experimental `kind-helm` minus cilium for the vind substrate
  (docs/vind.md). Stages are NOT envs (see docs/kargo-promotion.md).
  `workload` is the one cluster env: the workload cluster's own slim Argo CD
  control plane (pull model — plain Applications tracking the promoted stage
  branch, plus a Kargo controller shard).
- `apps/infra/<component>/` — platform components. Two shapes:
  - **Remote Helm chart**: `values.yaml` (shared) + `envs/kind/values.yaml`
    (the shared **class** overlay both flavors reuse). The chart version is
    pinned in the ApplicationSet element lists in `envs/*/appset-*.yaml`.
    Flavor-specific components (argo-cd, cilium bootstrap) instead carry
    `envs/kind-olm` / `envs/kind-helm` overlays.
  - **Local chart or Kustomize/OLM**: `Chart.yaml` + `templates/`, or
    `base/` + `envs/kind/` overlays.
- `apps/apps/<app>/` — workload apps (e.g. `orders`) as Kustomize `base/` +
  `envs/kind/` class overlays and `stages/<stage>/` promotion overlays.
  **Keep Argo CD resources out of `apps/`** by design —
  this preserves separation and fast local testing.
- `tools/` — helper Bash scripts (`argocd.sh`, `gen-keys.sh`,
  `validate.sh`, `host-port`, `cloud-provider-kind`, `vind.sh`, the `kargo-*` demo/wiring scripts, …).
- `assets/kargo/manifest-kargo.yaml` — the Kargo project, warehouses and
  stages (applied by `make kargo-setup`, not by Argo CD).
- `tf/` — the OpenTofu module (the cluster-lifecycle **engine**): `make -C tf
  apply` creates the `kind` cluster → cilium → Argo CD → root app, driven
  entirely by `tf/main.tf`; teardown is `make -C tf quick-destroy`. The root
  `Makefile`'s `cluster-*` targets are the human front door that wrap these.
- `.github/workflows/` — CI.
- `test/` — Go/Ginkgo tests: the Hub's Baseline check against the live
  cluster, plus unit tests (label `unit`) that need none.
- `rendered/` on `wip` is a stale seed; the live Rendered Configs are on the
  machine-owned `rendered` branch.

## App-of-Apps chain

`root` (`envs/<env>/app-root.yaml`, points at `envs/<env>`)
→ ApplicationSets (`infra-helm`, `infra-helm-local`, `infra-misc`) and the
`argo-cd` Application → individual components under `apps/infra`; plus
`rendered-apps` → one `<app>-<stage>` Application per Rendered Config.
The `workload` env has no checked-in `app-root.yaml`; its root app is
templated from `envs/app-root.tmpl.yaml` by `tf/main.tf`.

`kind-helm` is the Hub and the only flavor with a Baseline. `kind-olm` is the
OLM flavor, once the local stand-in for OpenShift, and shares its secondary
status: supported, kept in step
with `kind-helm` and validated statically (`tools/validate.sh kind-olm` in
CI). It was last verified live on 2026-12-20 (`make cluster-olm-up`, on its
own Gitea: every app Synced/Healthy); the Baseline is Hub-only (it expects the
helm release's `argo-cd-argocd-server`, the operator's is `argocd-server`).
Its OLM operators follow their catalog channels and can trail the Hub's
charts: cert-manager on kind-olm is v1.16.5, on the Hub v1.22.0 (accepted, so
anything shared must work on both).

The olm-less `kind-helm` env replaces the OLM-provided operators of
`kind-olm` with helm charts (argo-cd chart instead of the ArgoCD CR,
cert-manager, grafana-operator). Both flavors' ApplicationSets reuse the shared
`envs/kind` per-component class overlays.

The whole hub — control plane (`envs/**`, root, argo-cd) and the infra
appsets — tracks a branch directly (currently `wip`; update across `envs`
with `make set-gitops-rev`), by default on the hub's in-cluster Gitea: a push
to GitHub does not reach it, `make gitea-push` does (README, "Choosing the
Hub's git server"). Kargo is an experiment, so it gates one hub app
only: `reflector` reads `stage/cluster-test` (kind-helm, kind-olm); `rendered-apps` reads the `rendered` branch. `make set-gitops-rev`
moves only the tracked branch: `rendered`, chart pins and the Workload
Cluster's `stage/cluster-prod` stay. Makefile variables: `ARGO_HELM_ENV`
(default `kind-helm`) the helm flavor values; `ARGO_CLASS` (default `kind`)
the shared class overlay.

Stage propagation is essential: read `docs/adr/0001-stage-propagation.md`
before touching `envs/`, `stages/`, the `rendered`/`stage/*` branches or
Kargo. Never add stage-named env folders.

Promotion uses **Kargo** (docs/kargo-promotion.md): per-app Rendered Configs
on the `rendered` branch (stages `test` → `prod`), and whole-env promotion
between clusters via `stage/cluster-*` branches (`cluster-test` on the hub →
`cluster-prod` on the workload kind cluster).

## Bootstrap: one entrypoint

The root `Makefile` is the front door. Its **Clusters** section
(`make cluster-up`, `cluster-workload-up`, `cluster-down`, `kargo-connect`)
brings everything up from scratch (cluster + cilium + Argo CD + root app) by
driving the OpenTofu module in `tf/` — it selects the right `tofu` workspace and
tfvars per cluster, only while it runs (`tools/in-tofu-workspace`), so callers
never run `tofu workspace` directly.

- `tf/` is the **engine** (the actual `apply`/`quick-destroy`), co-located with
  the `.tf` it must run beside. `make -C tf apply` still works for tofu-savvy
  use; the root targets wrap it. Workspace → tfvars → kind cluster:
  `default` → `sample-helm.tfvars` → `argocd-conductr-helm` (the hub);
  `workload` → `workload.tfvars` → `argocd-conductr-workload`; `vind` →
  `vind-helm.tfvars` (external cluster, via `make vind-up`). `olm` →
  `terraform-batman.tfvars` → `argocd-conductr` (kind-olm, via
  `make cluster-olm-up`, which also reads its own Gitea by default; the
  Gitea targets act on it with `HUB_CLUSTER=argocd-conductr`).
  `tf/terraform.tfvars` is optional, local and auto-loaded under them.
- There is no path without OpenTofu: the old install-into-an-existing-cluster
  targets are gone.

## Common commands

| Command | Purpose |
| --- | --- |
| `make` | List available targets (root `Makefile`) |
| `make cluster-up` | Bring up the default hub cluster (helm) - wraps OpenTofu in `tf/` |
| `make cluster-olm-up` | Bring up the kind-olm flavor (`argocd-conductr`) on its own Gitea, like the hub |
| `make cluster-workload-up` | Bring up the second "workload" cluster (pull model), from the same `GIT_SERVER` as the hub |
| `make kargo-connect` | Wire the workload Kargo shard to the hub control plane |
| `make cluster-down [CLUSTER=hub\|olm\|workload]` | Tear down a cluster, the hub by default (`make -C tf quick-destroy` acts on the selected tofu workspace) |
| `make vind-up` / `make vind-down` | Experimental: the helm-flavor cluster on vind instead of kind |
| `make gitea-push` / `make gitops-switch TO=…` | The Hub reads its in-cluster Gitea by default (`make cluster-up GIT_SERVER=github\|<repo URL>` otherwise); push the current branch there (envs rewritten to read it, only there); switch a running Hub (README) |
| `make kargo-setup` | Apply the Kargo project + git credentials for the server the hub reads (Gitea; GitHub needs `GITHUB_USERNAME`/`GITHUB_PAT`) |
| `make kargo-demo` / `make kargo-cluster-demo` | End-to-end promotion demos (commit and push to `wip`) |
| `make install-tools` | Install pinned tools via `mise` |
| `make test` | The Hub's Baseline check (`CONTEXT.md`): waits up to `BASELINE_SETTLE_TIMEOUT` (20m) for every Application Synced/Healthy and only `Watchdog` firing; needs the Main checkout's live Hub |
| `make test-watch` | `ginkgo watch ./...` |
| `make lint` | `go vet` + `tflint --recursive` |
| `make fmt` | `tofu fmt --check --recursive` |
| `make gator-verify` | OPA Gatekeeper constraint tests |
| `make test-prom-rules` | `promtool` unit tests for Prometheus rules |
| `make argocd-initial-admin-password` / `argocd-admin-login` | Argo CD admin access |
| `make argocd-disable-sync` / `argocd-enable-sync` | Pause/resume sync for all apps |

CI: the **Pull Request** workflow (`.github/workflows/pr.yml`) runs `make fmt`,
`make lint`, `make gator-verify`, and `make test-prom-rules`. The **test**
workflow runs `tools/validate.sh` (`kubeconform` manifest validation). Tools
are provisioned with `jdx/mise-action`.

## Tooling & environment

- Tool versions are pinned in `.tool-versions` and installed with **`mise`**,
  the only tool manager (`sops`, `tflint`, `opentofu`, `gator`, `kubeconform`,
  `kustomize`, `yq`, `promtool`, `helm`, `argocd`).
- Languages present: Go (`test/`), Clojure
  (`apps/infra/monitoring-webhook/src/server.clj`, `apps/infra/olmv1`), and Bash.
- Image pulls are a large part of a cold kind start. Pull-through registry caches are
  opt-in per machine: `containerd_config_patches` in the gitignored
  `tf/terraform.tfvars` (example in `tf/sample.tfvars`). The hub, workload and kind-olm
  var-files set none on purpose; keep it that way, and point a human who asks
  about slow cold starts at this option (a change recreates the cluster).

## Secrets

Prefer **Sealed Secrets** (`kubeseal`, cert at `assets/kubeseal.pem`); **SOPS**
with `age`/GPG is also supported (`tools/gen-keys.sh`). The hub's one
out-of-git input is the sealed-secrets key, `secret-sealed-secrets.yaml` at
the repo root (gitignored), applied at bootstrap via `bootstrap_path` in
`tf/sample-helm.tfvars`; `make cluster-up` refuses to start without it.
Never commit plaintext secrets or private keys.

## Coding principles

When writing code, you MUST follow these principles:
- Code should be easy to read and understand.
- Keep the code as simple as possible. Avoid unnecessary complexity.
- Use meaningful names for variables, functions, etc. Names should reveal
  intent.
- Functions should be small and do one thing well. They should not exceed a few
  lines.
- Function names should describe the action being performed.
- Prefer fewer arguments in functions. Ideally, aim for no more than two or
  three.
- Only use comments when necessary, as they can become outdated. Instead, strive
  to make the code self-explanatory.
- When comments are used, they should add useful information that is not readily
  apparent from the code itself.
- Properly handle errors and exceptions to ensure the software's robustness.
- Use exceptions rather than error codes for handling errors.
- Consider security implications of the code. Implement security best practices
  to protect against vulnerabilities and attacks.
- Adhere to these 4 principles of Functional Programming:
  1. Pure Functions
  2. Immutability
  3. Function Composition
  4. Declarative Code
- Do not use object oriented programming.

## Agent skills

### Issue tracker

Plans and their Tickets live in `docs/plans/<slug>/` (spec + `issues/NN-*.md`);
the Backlog is `docs/TODO.md`. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default roles, written as the ticket's `Status:` line. See
`docs/agents/triage-labels.md`.

### Domain docs

Single-context: `CONTEXT.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Lanes

A Lane is one agent's own git worktree and branch of this repo; the human
keeps the main checkout and merges what a Lane hands back. Several agents
can work here at once, each in its own Lane on branch `feature-<lane>`.
This repo's specifics:

- **Base `wip`.** `.lane` names it: Lanes are cut from `wip`, the
  long-lived working branch, and count as merged once in `wip`. `main`
  trails it.
- **Single-runtime.** The clusters belong to the Main checkout. Their
  OpenTofu state (`tf/terraform.tfstate`, its workspaces) and the local
  `tf/terraform.tfvars` are gitignored and stay there, and the kind cluster
  names are fixed (`argocd-conductr-helm` for the hub,
  `argocd-conductr-workload`). A Lane has no state, so its
  `make cluster-up` would build a second cluster under the same name.
- **Per machine.** Other copies run on the same machine, in other accounts
  too, so no host port or `/tmp` path is fixed. `make cluster-up` publishes
  the Argo CD server on a host port picked once per checkout and workspace
  (`tools/host-port`, kept in the gitignored `tf/.argocd-port-<workspace>`)
  and prints its URL; when something else holds that port, the apply
  refuses, and `make -C tf repick-argocd-port` picks another (the next apply
  recreates the cluster on it). Port-forwards and `run-registry` take a free
  or kept port the same way; `tools/validate.sh` works in a fresh temp
  directory.
- **What a Lane runs:** the static checks, `make fmt`, `make lint`,
  `make gator-verify`, `make test-prom-rules`, `tools/validate.sh` and the
  cluster-free unit tests (`go test ./test -ginkgo.label-filter=unit`). Never
  from a Lane, unless a human says so: `make cluster-up`,
  `cluster-olm-up`, `cluster-workload-up`, `cloud-provider-kind`, `cluster-down`, `vind-up`, `vind-down`,
  `kargo-connect`, `kargo-setup`, `kargo-demo`, `kargo-cluster-demo` (the
  demos also push to `wip`), `gitea-hub`, `gitea-push`, `gitops-push`, `gitops-switch`, anything under `make -C tf`, the `argocd-*` targets
  and `make test`, which acts on the Main checkout's running cluster.
- **Files.** Nothing is copied from the Main checkout: `keys/`, the tofu
  state and `tf/terraform.tfvars` stay there on purpose, so there is no
  `.worktreeinclude`, `lane-setup` or `lane-teardown`.
