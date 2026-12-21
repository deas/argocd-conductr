# 09 — Hub targets act on the current kube context, not the Hub

Status: ready-for-agent
Blocked by: none

**What to build:** the targets that act on the Hub reach the Hub whatever
the current kube context is, and `make test` fails within seconds when the
cluster cannot be reached.

Seen on 2026-12-21 while validating `main` across every cluster:
- `make cluster-workload-up` left the current context on
  `kind-argocd-conductr-workload`. The `make kargo-cluster-demo` that the
  workflow runs next then failed with "project namespace 'kargo-default'
  missing". The namespace was there, but on the Hub.
- After `make cluster-up` and `cluster-down CLUSTER=olm`, the current context still
  named the deleted `kind-argocd-conductr`. A tofu destroy does not remove
  its kubeconfig entry. `make test` then retried "connection refused"
  until its 20-minute settle timeout.

Plain `kubectl` with no `--context` appears in `tools/kargo-promo-demo.sh`,
`tools/kargo-cluster-demo.sh` (for the Hub side), `tools/kargo-setup`, the
`argocd-*` targets and the Go Baseline (`test/cluster_test.go`, "loads the
current kubeconfig context"). Targets that already pass a `--context` are
fine, for example `kargo-connect` and `tools/gitea`.

Suggested shape: a single Hub context, derived from `HUB_CLUSTER`
(`kind-$(HUB_CLUSTER)`), that every Hub-side command passes on. The Go test
reads it from an environment variable and falls back to the current context.
Every cluster-teardown target removes the cluster's kubeconfig entry, or
at least does not leave the current context pointing at it.

Acceptance criteria:
- [ ] With the current context on the workload cluster, or on a deleted
      one, `make kargo-setup`, `make kargo-demo`, `make kargo-cluster-demo`
      and `make test` still act on the Hub. `HUB_CLUSTER=argocd-conductr`
      makes them act on kind-olm.
- [ ] `make test` against an unreachable cluster fails fast and names
      the context it tried.
- [ ] `make cluster-down CLUSTER=…` leaves no context for the deleted
      cluster.
- [ ] `docs/workflow.md` says which context each loop uses.
- [ ] Static checks pass. The live check is for the Main checkout, not a Lane.
