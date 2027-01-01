---
id: ARGO-10
title: 'baseline-check 03: Stuck pods as evidence on failure'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.721Z'
labels: []
milestone: m-2
dependencies:
  - ARGO-8
documentation:
  - docs/plans/baseline-check/spec.md
type: task
ordinal: 10000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:12Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [baseline-check](../../plans/baseline-check/spec.md). Needs the Main checkout's live Hub — not a
Worktree task.

### What to build

When the Hub Baseline check fails, its report also lists the pods (all
namespaces) that are neither Running nor Completed, each with namespace, name
and reason (e.g. ImagePullBackOff, CrashLoopBackOff, Pending). Stuck pods are
evidence that explains a failure. They never fail the check by themselves,
because the Baseline's definition is Applications plus alerts.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Table-driven cases pass without a cluster: Baseline met with a stuck pod present → still met; Baseline not met → reasons include the stuck pods.
- [x] #2 On a live failure, the report shows stuck pods with namespace, name and reason, from the last poll only.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

- Done in the "stuck pods as evidence" commit. A Running pod with a waiting
  container (CrashLoopBackOff) also counts as stuck; the classification is
  unit-tested apart from the verdict. Proven live: a missing metrics-server
  image tag (86469fa, reverted in 6205c25) failed with
  `Application argocd/metrics-server is Synced/Progressing: ...` followed by
  `evidence: pod openshift-user-workload-monitoring/metrics-server-... is stuck: ErrImagePull`;
  after the revert `make test` passed in 135s.

---
<!-- COMMENTS:END -->
