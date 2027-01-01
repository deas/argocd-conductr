---
id: ARGO-74
title: 'sync-rehearsal 04: make gitea-push is gated on the Rehearsal'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.922Z'
labels: []
milestone: m-11
dependencies:
  - ARGO-72
documentation:
  - docs/plans/sync-rehearsal/spec.md
type: task
ordinal: 74000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [sync-rehearsal](../../plans/sync-rehearsal/spec.md). Buildable in a worktree; proving it pushes
to the Hub's Gitea, which only the Main checkout does.

**What to build:** `make gitea-push` refuses to push when the Sync
Rehearsal of the Hub's Env (`ARGO_HELM_ENV`) fails. `REHEARSAL=skip`
overrides it and says so loudly.

Status before the conversion: done — proven in the worktree; the Main-checkout proof is the human's
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A failing Rehearsal stops the push before anything reaches Gitea, with the Rehearsal's report.
- [x] #2 `REHEARSAL=skip make gitea-push` pushes and prints that the Rehearsal was skipped.
- [x] #3 `make cluster-up`'s own push (via `gitea-hub`) is gated the same way.
- [x] #4 `docs/workflow.md`'s Change loop reads commit → Rehearsal → `gitea-push` → `make test`; AGENTS.md lists the Rehearsal among what a worktree runs.
- [ ] #5 Proven in the Main checkout: a breaking commit is refused, the override pushes it, the revert passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-22 — `tools/rehearse-commit <env>` rehearses the committed HEAD (a
`git archive` in a temp dir), which is what gitops-push sends, and runs
first in `make gitea-push`; the Env is kind-olm on `HUB_CLUSTER=argocd-conductr`,
else `ARGO_HELM_ENV`. `gitea-hub` (so `cluster-up` and `cluster-olm-up`) and
the Kargo demos push through it. Proven in the worktree without a push: HEAD
passes in about 40s; a commit with `.spec.replica` on the orders Deployment
fails naming both orders apps, even with the fix uncommitted in the working
tree; `REHEARSAL=skip` prints the skip and exits 0. The Main-checkout proof
(refused, override pushes, revert passes) still needs the Hub.

---
<!-- COMMENTS:END -->
