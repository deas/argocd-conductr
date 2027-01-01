---
id: ARGO-9
title: 'baseline-check 02: Firing alerts join the Baseline'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.609Z'
labels: []
milestone: m-2
dependencies:
  - ARGO-8
documentation:
  - docs/plans/baseline-check/spec.md
type: task
ordinal: 9000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:12Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [baseline-check](../../plans/baseline-check/spec.md). Needs the Main checkout's live Hub — not a
Worktree task.

### What to build

The Hub Baseline check also requires that Prometheus's firing alerts are
exactly `{Watchdog}`. Find the Hub's Prometheus through the Service the
prometheus-operator governs (in any namespace; no hard-coded namespace, so
`openshift` Ticket 02's renaming can't break it), and read its alerts API
through the Kubernetes API server's service proxy (no port-forward, no host
port). Extend the plain data and the pure verdict function. Firing alerts
other than `Watchdog` fail, named with their identifying labels (alert name,
job, namespace, Application name where present). Pending alerts are ignored.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Table-driven cases pass without a cluster: only Watchdog firing → met; another alert firing → not met, naming it with its labels; non-Watchdog alerts only pending → met; Watchdog missing → not met.
- [x] #2 No Prometheus Service found, more than one found, or the alerts API unreachable → the check fails with a clear reason (never "no alerts").
- [x] #3 `make test` passes against a Hub that meets the Baseline.
- [x] #4 Against a Hub with a non-Watchdog alert firing, `make test` fails and names that alert.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

- Done in 55e8596. Discovery failures (none, two) are unit-tested with
  client-go's fake clientset; an unreachable alerts API surfaces as the read
  error in the failure. Proven live: a temporary `vector(1)` rule (49a907f,
  reverted in ddd3f2b) failed the check with
  `alert BaselineProbe is firing (job=baseline-probe)`; after the revert
  `make test` passed in 270s. The proxy uses the Service's port *name*
  (`http-web` on the Hub), read from the Service, not hard-coded.

---
<!-- COMMENTS:END -->
