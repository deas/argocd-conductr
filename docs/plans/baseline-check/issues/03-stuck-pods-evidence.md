# 03 — Stuck pods as evidence on failure

Status: ready-for-agent
Blocked by: 01

Spec: [baseline-check](../spec.md). Needs the Main checkout's live Hub — not a
Lane task.

## What to build

When the Hub Baseline check fails, its report also lists the pods (all
namespaces) that are neither Running nor Completed, each with namespace, name
and reason (e.g. ImagePullBackOff, CrashLoopBackOff, Pending). Stuck pods are
evidence that explains a failure. They never fail the check by themselves,
because the Baseline's definition is Applications plus alerts.

## Acceptance criteria

- [ ] Table-driven cases pass without a cluster: Baseline met with a stuck pod present → still met; Baseline not met → reasons include the stuck pods.
- [ ] On a live failure, the report shows stuck pods with namespace, name and reason, from the last poll only.
