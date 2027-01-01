---
id: ARGO-87
title: 'tooling-dx 12: Drop the Argo CD server replica spec'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:10Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 87000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Worktree-safe to write; proving it is Main checkout only (`make test`).

**Why:** `test/argocd_server_test.go` checks that `argo-cd-argocd-server`
has its desired ready replicas. That is one component's health, which the
Baseline already judges: a Deployment short of ready replicas makes the
`argo-cd` Application not Healthy, and the Baseline fails naming it. The
spec duplicates the Baseline and does not fit what `test/` is for
(`test/README.md`). The baseline-check spec's user story 21 kept it only
so nothing already covered was lost.

**What to do:** remove `test/argocd_server_test.go`, after confirming the
Baseline covers the same failure.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Confirmed on the Hub: with the server Deployment scaled short of its replicas (or its pod held unready), the Baseline names the `argo-cd` Application as not Healthy. Restore the Deployment afterwards; if self-heal undoes the change too fast to observe, say so and use a pod made unready instead.
- [ ] #2 `test/argocd_server_test.go` is gone, and nothing else references it (`newClientset` stays if other specs use it, else it goes too).
- [ ] #3 `go vet ./test` and `go test ./test -ginkgo.label-filter=unit` pass; `make test` on a healthy Hub passes.
- [ ] #4 The baseline-check spec's user story 21 gets a dated note that the server spec was dropped as covered by the Baseline.
<!-- AC:END -->
