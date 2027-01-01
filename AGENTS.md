# AGENTS.md

## What this repo is

A self-managed **Argo CD GitOps** monorepo ("Argo CD Conductr") that deploys a
Kubernetes platform and its workloads following the **App-of-Apps** pattern. It
targets `kind` first, and vanilla Kubernetes. The change process starts on
localhost; experimentation and production must not conflict.

**Goals.** The primary goal is a fast feedback cycle for Argo CD based
development, from a change on localhost to production. Observability follows
from it: it is how issues get detected early. It also supports security, the
other major goal. Weigh every change against these goals.

**How the feedback cycle works.** `make cluster-up` builds the Hub (kind,
Cilium, Argo CD, root app); Argo CD then deploys everything from git. A
change goes edit → commit → `make gitea-push`, which runs the Sync Rehearsal
(the Hub's render applied to a throwaway API server) and refuses a commit
that would not sync, then pushes to the Hub's in-cluster Gitea; Argo CD syncs
in seconds. `make test` then checks the Baseline: every app Synced/Healthy,
no alert firing but `Watchdog`. Kargo promotion onward is a Trial.

- **Observability:** kube-prometheus-stack, Grafana, metrics-server;
  components ship their own ServiceMonitors, alert rules and dashboards. A
  firing alert fails the Baseline. Alerts do not leave the cluster yet
  (Alertmanager's receiver is `null`; Argo CD Notifications has no
  subscriptions).
- **Security:** nothing secret in git (the Hub makes its own CA and
  credentials in the cluster); Sealed Secrets for anything else; Kyverno admission
  policies on the helm flavors (a Trial), Gatekeeper on kind-olm, and
  `make policy-check` against the render; Tetragon runtime policies (a
  Trial).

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

## Guiding principles

Speed and security come first; stability follows from them. **Build for
change** is how we get all three.

- **Speed** (agility): short cycles from localhost to production. Prefer small,
  reversible changes over long preparation.
- **Security**: never traded for speed. If the two conflict, find a faster
  secure way or ask a human maintainer.
- **Stability**: comes from small changes and fast recovery, not from slowing
  down. Accept a recoverable outage; never accept data loss.
- **Build for change**: the next change should be cheap and safe. Keep parts
  small, simple and replaceable, and carry old systems forward in steps rather
  than rewriting them. Don't build for imagined futures: simple code is easier
  to change than flexible code.

The other goals, in [`README.md`](./README.md#goals), are weighed after these.

## Repository layout

- `envs/<env>/` — Argo CD bootstrap manifests only (root `Application` +
  `ApplicationSet`s). No component config lives here. An env names a
  **cluster class + bootstrap flavor**: `kind-olm` (kind, OLM-bootstrapped)
  and `kind-helm` (kind, helm-only — the hub). `vind-helm` is the
  experimental `kind-helm` minus cilium for the vind substrate
  (docs/vind.md). Stages are NOT envs (see docs/kargo-promotion.md).
  `workload` is the one cluster env: the workload cluster's own slim Argo CD
  control plane (pull model — plain Applications reading its Gate
  `stage/cluster-prod`, plus a Kargo controller shard).
- `apps/infra/<component>/` — platform components. Two shapes:
  - **Remote Helm chart**: `values.yaml` (shared) + `envs/kind/values.yaml`
    (the shared **class** overlay both flavors reuse). The chart version is
    pinned in the ApplicationSet element lists in `envs/*/appset-*.yaml`.
    Flavor-specific components (argo-cd, cilium bootstrap) instead carry
    `envs/kind-olm` / `envs/kind-helm` overlays.
  - **Local chart or Kustomize/OLM**: `Chart.yaml` + `templates/`, or
    `base/` + `envs/kind/` overlays.
- `apps/apps/<app>/` — workload apps (e.g. `orders`) as Kustomize `base/` +
  `envs/kind/` class overlays; no folder is named after a stage.
  **Keep Argo CD resources out of `apps/`** by design —
  this preserves separation and fast local testing.
- `tools/` — helper Bash scripts (`argocd.sh`, `gen-keys.sh`,
  `render-env.sh`, `record-session`, `record-from-clone`, `rehearse-commit`, `policy-check`, `check-tickets`, `host-port`, `cloud-provider-kind`, `vind.sh`, the `kargo-*` demo/wiring scripts, …).
- `assets/kargo/manifest-kargo.yaml` — the Kargo project, warehouses and
  stages (applied by `make kargo-setup`, not by Argo CD).
- `tf/` — the OpenTofu module (the cluster-lifecycle **engine**): `make -C tf
  apply` creates the `kind` cluster → cilium → Argo CD → root app, driven
  entirely by `tf/main.tf`; teardown is `make -C tf quick-destroy`. The root
  `Makefile`'s `cluster-*` targets are the human front door that wrap these.
- `.github/workflows/` — CI.
- `test/` — Go/Ginkgo tests: the Hub's Baseline check against the live
  cluster, plus unit tests (label `unit`) that need none; `test/README.md` says what belongs there.

## App-of-Apps chain

`root` (`envs/<env>/app-root.yaml`, points at `envs/<env>`)
→ ApplicationSets (`infra-helm`, `infra-helm-local`, `infra-misc`) and the
`argo-cd` Application → individual components under `apps/infra`; plus
the `orders` Application → `apps/apps/orders/envs/kind`.
The `workload` env has no checked-in `app-root.yaml`; its root app is
templated from `envs/app-root.tmpl.yaml` by `tf/main.tf`.

`kind-helm` is the Hub and the only flavor with a Baseline. `kind-olm` is the
OLM flavor, once the local stand-in for OpenShift, and shares its secondary
status: supported, kept in step
with `kind-helm` and checked statically (its Sync Rehearsal in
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
appsets — tracks `main`, the only long-lived branch
(`docs/adr/0002-one-branch-one-pipeline.md`), by default on the hub's in-cluster Gitea: a push
to GitHub does not reach it, `make gitea-push` does (README, "Choosing the
Hub's git server"). No Hub app reads a Gate. Every branch, worktrees included,
names `main` in its pins, and `envs/workload` names only its Gate
`stage/cluster-prod` (a unit test checks both), so merging one never
re-points a cluster. Makefile variables: `ARGO_HELM_ENV`
(default `kind-helm`) the helm flavor values; `ARGO_CLASS` (default `kind`)
the shared class overlay.

Stage propagation is essential: read `docs/adr/0002-one-branch-one-pipeline.md`
(it supersedes 0001) before touching `envs/`, the `stage/*` Gates or Kargo.
Never add stage-named env folders.

Promotion uses **Kargo**, a Trial (docs/kargo-promotion.md): one pipeline
of whole clusters. Every `main` commit is Freight; `cluster-test` is the
Hub, which has no Gate and only checks that its root app synced the commit;
`cluster-prod` is the workload kind cluster, and a promotion moves its Gate
`stage/cluster-prod` to the Freight's commit (`force`, so a rollback is a
promotion too). Everything on the workload cluster reads that Gate, its
Argo CD and Kargo shard included; its root app comes from OpenTofu
(`gitops_revision` in `tf/workload.tfvars`).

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

## Workflow: the loops

The root Makefile's workflow is seven loops, each described in
[`docs/workflow.md`](docs/workflow.md) (what it acts on, needs, and when it
is done); `make` lists every target.

| Loop | Core commands | Main checkout only |
| --- | --- | --- |
| Static checks | `make fmt`, `make lint`, `make gator-verify`, `make policy-check`, `make check-tickets`, `make test-prom-rules`, unit tests, `make shared-pins`, `make rehearsal` for every Env (what CI runs) | no |
| Bring up | `make cluster-up` → `make test` (also `cluster-olm-up`, `cluster-workload-up` + `kargo-connect`, `vind-up`) | yes |
| Change | commit → `make gitea-push` (Sync Rehearsal, then push; `REHEARSAL=skip` overrides) → `make test` | yes |
| Switch git server | `make gitops-switch TO=github\|gitea\|<repo URL>` | yes |
| Promote | `make kargo-setup` → `make kargo-cluster-demo` (it pushes to the tracked branch) | yes |
| Release (operator only) | `make test` → `git push origin main` (`main` is the only long-lived branch, ADR 0002) | yes |
| Tear down | `make cluster-down [CLUSTER=hub\|olm\|workload]`, `make vind-down` | yes |

When you add, rename or remove a target a loop uses, update
`docs/workflow.md` in the same commit. A unit test fails when a doc names a
`make` target that no Makefile documents with `##`.

## Tooling & environment

- Tool versions are pinned in `.tool-versions` and installed with **`mise`**,
  the only tool manager (`sops`, `tflint`, `opentofu`, `gator`, `kyverno`, the envtest API server,
  `kustomize`, `yq`, `jq`, `promtool`, `helm`, `argocd`).
- Languages present: Go (`test/`), Clojure
  (`apps/infra/monitoring-webhook/src/server.clj`, `apps/infra/olmv1`), and Bash.
- Image pulls are a large part of a cold kind start. Pull-through registry caches are
  opt-in per machine: `containerd_config_patches` in the gitignored
  `tf/terraform.tfvars` (example in `tf/sample.tfvars`). The hub, workload and kind-olm
  var-files set none on purpose; keep it that way, and point a human who asks
  about slow cold starts at this option (a change recreates the cluster).

## Secrets

Prefer **Sealed Secrets** (`kubeseal`, not pinned in `.tool-versions`; cert at `assets/kubeseal.pem`); **SOPS**
with `age`/GPG is also supported (`tools/gen-keys.sh`). A fresh clone needs
no key: what the Hub needs secret (the `custom-ca` CA, Velero's `velero-s3`
credentials) is made in the cluster, and the sealed-secrets controller makes
its own key. An owner's key at `secret-sealed-secrets.yaml` (repo root,
gitignored) is applied at bootstrap when it exists (`bootstrap_path`). Keep
it that way: anything the Hub needs must work from a fresh clone alone.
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

Tickets are in `docs/backlog/`, worked on with the `backlog` command. Plans
are `docs/plans/<slug>/spec.md`. See `docs/agents/issue-tracker.md`. Our rules
win over the tool's own guide (`backlog agent-instructions`). Above all, an
agent stops at `in-review` and never sets `done`.

### Triage labels

See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `CONTEXT.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Worktrees

Agents may work in their own git worktree and branch of this repo; the
human keeps the Main checkout and merges what a worktree hands back.
This repo's specifics:

- **Base `main`.** Worktree branches are cut from `main`, the only
  long-lived branch (ADR 0002), and count as merged once in `main`. They
  merge without a rebase.
- **Hand-back.** An agent's work ends as a pushed `feature-*` branch; the
  operator opens the pull request against `main` and merges it. An agent never
  pushes `main`, a Gate (`stage/*`) or a tag to GitHub, never force-pushes a
  branch it did not create, and never merges. A GitHub ruleset keeps everyone
  but the owner off `main`. The Release, `git push origin main`, is the
  operator's.
- **Single-runtime.** The clusters belong to the Main checkout. Their
  OpenTofu state (`tf/terraform.tfstate`, its workspaces) and the local
  `tf/terraform.tfvars` are gitignored and stay there, and the kind cluster
  names are fixed (`argocd-conductr-helm` for the hub,
  `argocd-conductr-workload`). A worktree has no state, so its
  `make cluster-up` would build a second cluster under the same name.
- **Docker.** The clusters need a rootful Docker daemon. With a rootless one,
  only the Static checks loop runs.
- **Per machine.** Other copies run on the same machine, in other accounts
  too, so no host port or `/tmp` path is fixed. `make cluster-up` publishes
  the Argo CD server on a host port picked once per checkout and workspace
  (`tools/host-port`, kept in the gitignored `tf/.argocd-port-<workspace>`)
  and prints its URL; when something else holds that port, the apply
  refuses, and `make -C tf repick-argocd-port` picks another (the next apply
  recreates the cluster on it). Port-forwards and `run-registry` take a free
  or kept port the same way; the Sync Rehearsal's API server takes
  free ports and a fresh temp directory.
- **A worktree is not the Main checkout**, so every loop marked "Main checkout
  only" (the index above, `docs/workflow.md`) is off-limits; Static checks
  is the worktree's loop.
- **What a worktree runs:** the static checks, `make fmt`, `make lint`,
  `make gator-verify`, `make policy-check`, `make check-tickets`, `make test-prom-rules`, `make shared-pins`, `make rehearsal` and the
  cluster-free unit tests (`go test ./test -ginkgo.label-filter=unit`). Never
  from a worktree, unless a human says so: `make cluster-up`,
  `cluster-olm-up`, `cluster-workload-up`, `cloud-provider-kind`, `cluster-down`, `vind-up`, `vind-down`,
  `kargo-connect`, `kargo-setup`, `record-bring-up`, `record-change-loop`, `record-refused-push`, `record-promotion`, `kargo-cluster-demo` (the
  demo also pushes to the tracked branch), `gitea-hub`, `gitea-push`, `gitops-push`, `gitops-switch`, anything under `make -C tf`, the `argocd-*` targets
  and `make test`, which acts on the Main checkout's running cluster.
- **Files.** Nothing is copied from the Main checkout: `keys/`, the tofu
  state and `tf/terraform.tfvars` stay there on purpose, so there is no
  `.worktreeinclude` and no setup or teardown.
