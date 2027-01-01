---
id: ARGO-84
title: 'tooling-dx 09: Hub targets act on the current kube context, not the Hub'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.670Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 84000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
  - at: '2027-01-01T12:12:19Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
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
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 With the current context on the workload cluster, or on a deleted one, `make kargo-setup`, `make kargo-demo`, `make kargo-cluster-demo` and `make test` still act on the Hub. `HUB_CLUSTER=argocd-conductr` makes them act on kind-olm.
- [x] #2 `make test` against an unreachable cluster fails fast and names the context it tried.
- [x] #3 `make cluster-down CLUSTER=…` leaves no context for the deleted cluster.
- [x] #4 `docs/workflow.md` says which context each loop uses.
- [x] #5 Static checks pass. The live check is for the Main checkout, not a worktree.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

Notes (2026-12-21): `HUB_CONTEXT` (default `kind-$(HUB_CLUSTER)`) is exported
by the Makefile and used by the Kargo scripts, `tools/argocd.sh`, the
kubectl-driven `argocd-*` targets and the Go Baseline (empty: current
context). A BeforeSuite checks the context answers within 10 s when cluster
specs run. `cluster-down` calls `tools/forget-kube-context`. Verified live
with the current context on the unreachable workload cluster: `make
kargo-setup` applied to the Hub, `make test` passed against the Hub;
`HUB_CONTEXT` on an unreachable or missing context fails in about 1 s,
naming it. `make kargo-demo` from the workload context also passed (bump to 9
promoted test -> prod on the Hub). So did `make kargo-cluster-demo`, run right after
`make cluster-workload-up` left the current context on the Workload Cluster:
APP_VERSION 10 promoted wip -> cluster-test (Hub) -> cluster-prod (Workload
Cluster).

---
<!-- COMMENTS:END -->
