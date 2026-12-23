# 03 — Stuck pods as evidence on failure

Status: done
Blocked by: 01

Spec: [baseline-check](../spec.md). Needs the Main checkout's live Hub — not a
Worktree task.

## What to build

When the Hub Baseline check fails, its report also lists the pods (all
namespaces) that are neither Running nor Completed, each with namespace, name
and reason (e.g. ImagePullBackOff, CrashLoopBackOff, Pending). Stuck pods are
evidence that explains a failure. They never fail the check by themselves,
because the Baseline's definition is Applications plus alerts.

## Acceptance criteria

- [x] Table-driven cases pass without a cluster: Baseline met with a stuck pod present → still met; Baseline not met → reasons include the stuck pods.
- [x] On a live failure, the report shows stuck pods with namespace, name and reason, from the last poll only.

## Comments

- Done in the "stuck pods as evidence" commit. A Running pod with a waiting
  container (CrashLoopBackOff) also counts as stuck; the classification is
  unit-tested apart from the verdict. Proven live: a missing metrics-server
  image tag (86469fa, reverted in 6205c25) failed with
  `Application argocd/metrics-server is Synced/Progressing: ...` followed by
  `evidence: pod openshift-user-workload-monitoring/metrics-server-... is stuck: ErrImagePull`;
  after the revert `make test` passed in 135s.
