# Copilot instructions

Self-managed **Argo CD GitOps** monorepo deploying a Kubernetes platform and its
workloads via the **App-of-Apps** pattern. Targets `kind` first (the Hub) and
vanilla Kubernetes; OpenShift/`crc` is secondary now, because full cluster
rebuild cycles there are too slow. See `AGENTS.md` and `README.md` for full
detail.

## How change works

State is **declarative**: edit manifests, commit, let Argo CD sync. Do not
`kubectl apply` to mutate cluster state except during bootstrap.

App-of-Apps chain: `root` (`envs/<env>/app-root.yaml`) → ApplicationSets
(`infra-helm`, `infra-helm-local`, `infra-misc`) → components under
`apps/infra`, plus `rendered-apps` → per-stage apps from the `rendered`
branch. The whole hub, control plane and infra appsets, tracks a branch
(currently `wip`; update with `make set-gitops-rev`). Kargo is an experiment
and does not gate the hub (docs/kargo-promotion.md). Stages are never envs:
Kargo promotes between them (docs/adr/0001-stage-propagation.md).

## Layout

- `envs/<env>/` — Argo CD bootstrap manifests only (root app + ApplicationSets).
  Envs name cluster class + bootstrap flavor: `kind-olm`, `kind-helm` (the
  default hub), experimental `vind-helm`; `workload` is the second cluster's
  own slim Argo CD.
- `apps/infra/<component>/` — platform components. Remote Helm charts use
  `values.yaml` + `envs/kind/values.yaml` (shared class overlay), with the
  version pinned in `envs/*/appset-*.yaml`. Local charts/Kustomize use
  `Chart.yaml`+`templates/` or `base/`+`envs/kind/`.
- `apps/apps/<app>/` — workload apps as Kustomize `base/` + `envs/kind/` +
  `stages/<stage>/`. **Keep Argo CD resources out of `apps/`.**
- `docs/` — `kargo-promotion.md`, `vind.md`, `finding-*.md`; Plans and
  Tickets in `docs/plans/<slug>/` (`docs/agents/issue-tracker.md`).
- `tools/` — Bash helpers. `tf/` — OpenTofu module that brings up everything
  from scratch (`kind` cluster → cilium → Argo CD → root app). The root
  `Makefile` is the front door and drives it: `make cluster-up` wraps
  `make -C tf apply` (picking the workspace + tfvars per cluster).

## Commands

Bootstrap a full `kind` environment from scratch with `make cluster-up`
(default helm hub) or `make cluster-workload-up` (second cluster); both wrap the
OpenTofu module in `tf/`. In a Lane (an agent's own worktree, see `AGENTS.md`)
run only the static checks below — never the cluster, `tf`, `argocd-*`,
`kargo-*` targets or `make test` (the Hub's Baseline check). Run `make` for
the full list.
CI (`pr.yml`) runs `make fmt`, `make lint`,
`make gator-verify`, `make test-prom-rules`; the test workflow runs
`tools/validate.sh` (`kubeconform`). Tools are pinned in `.tool-versions` and
installed via `mise`.

## Conventions

- Functional style: pure functions, immutability, composition, declarative code.
  No OOP. Small, well-named functions; handle errors via exceptions.
- Secrets: prefer **Sealed Secrets** (`kubeseal`); SOPS/`age` also supported.
  Never commit plaintext secrets or private keys.
