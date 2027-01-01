# Copilot instructions

Self-managed **Argo CD GitOps** monorepo deploying a Kubernetes platform and its
workloads via the **App-of-Apps** pattern. Targets `kind` first (the Hub) and
vanilla Kubernetes; OpenShift/`crc` is secondary now, because full cluster
rebuild cycles there are too slow. See `AGENTS.md` and `README.md` for full
detail.

The primary goal is a fast feedback cycle for Argo CD based development.
Observability follows from it, detecting issues early, and supports
security, the other major goal.

The cycle: commit → `make gitea-push` (Sync Rehearsal first, refuses a
commit that would not sync) → Argo CD syncs from the Hub's Gitea →
`make test` checks the Baseline (apps Synced/Healthy, no alert firing but
`Watchdog`). A firing alert fails the Baseline; alerts are not routed out of
the cluster yet.

## How change works

State is **declarative**: edit manifests, commit, let Argo CD sync. Do not
`kubectl apply` to mutate cluster state except during bootstrap.

App-of-Apps chain: `root` (`envs/<env>/app-root.yaml`) → ApplicationSets
(`infra-helm`, `infra-helm-local`, `infra-misc`) → components under
`apps/infra`, plus the `orders` app → `apps/apps/orders/envs/kind`. The whole hub, control plane and infra appsets, tracks a branch
(`main`, the only long-lived branch; docs/adr/0002-one-branch-one-pipeline.md). Kargo is a Trial
(docs/kargo-promotion.md): the Hub is its first stage and has no Gate; a
promotion moves the second cluster's Gate `stage/cluster-prod` to a commit
of `main`, and everything in `envs/workload` reads that Gate. Stages are
never envs.

## Layout

- `envs/<env>/` — Argo CD bootstrap manifests only (root app + ApplicationSets).
  Envs name cluster class + bootstrap flavor: `kind-olm`, `kind-helm` (the
  default hub), experimental `vind-helm`; `workload` is the second cluster's
  own slim Argo CD, reading its Gate.
- `apps/infra/<component>/` — platform components. Remote Helm charts use
  `values.yaml` + `envs/kind/values.yaml` (shared class overlay), with the
  version pinned in `envs/*/appset-*.yaml`. Local charts/Kustomize use
  `Chart.yaml`+`templates/` or `base/`+`envs/kind/`.
- `apps/apps/<app>/` — workload apps as Kustomize `base/` + `envs/kind/`. **Keep Argo CD resources out of `apps/`.**
- `docs/` — `kargo-promotion.md`, `vind.md`, `finding-*.md`; Plans in
  `docs/plans/<slug>/`, Tickets in `docs/backlog/` (`docs/agents/issue-tracker.md`).
- `tools/` — Bash helpers. `tf/` — OpenTofu module that brings up everything
  from scratch (`kind` cluster → cilium → Argo CD → root app). The root
  `Makefile` is the front door and drives it: `make cluster-up` wraps
  `make -C tf apply` (picking the workspace + tfvars per cluster).

## Commands

The root Makefile's workflow is seven loops, described in `docs/workflow.md`;
`make` lists every target. Loops marked "Main checkout only" act on a
cluster or a git server: never run them from any other checkout (a
worktree has no cluster state).

| Loop | Core commands | Main checkout only |
| --- | --- | --- |
| Static checks | `make fmt`, `make lint`, `make gator-verify`, `make policy-check`, `make check-tickets`, `make test-prom-rules`, unit tests, `make shared-pins`, `make rehearsal` for every Env (what CI runs) | no |
| Bring up | `make cluster-up` → `make test` (also `cluster-olm-up`, `cluster-workload-up` + `kargo-connect`, `vind-up`) | yes |
| Change | commit → `make gitea-push` (Sync Rehearsal, then push; `REHEARSAL=skip` overrides) → `make test` | yes |
| Switch git server | `make gitops-switch TO=github\|gitea\|<repo URL>` | yes |
| Promote | `make kargo-setup` → `make kargo-cluster-demo` (it pushes to the tracked branch) | yes |
| Release (operator only) | `make test` → `git push origin main` (`main` is the only long-lived branch, ADR 0002) | yes |
| Tear down | `make cluster-down [CLUSTER=hub\|olm\|workload]`, `make vind-down` | yes |

Tools are pinned in `.tool-versions` and installed via `mise`.

## Conventions

- Functional style: pure functions, immutability, composition, declarative code.
  No OOP. Small, well-named functions; handle errors via exceptions.
- Secrets: prefer **Sealed Secrets** (`kubeseal`); SOPS/`age` also supported.
  Never commit plaintext secrets or private keys. A fresh clone must reach
  the Baseline with no key: what the Hub needs secret is made in the cluster.
