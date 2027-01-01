---
id: ARGO-24
title: 'multi-cluster-ocm 04: Bring back OCM''s empty state'
status: done
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.927Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/multi-cluster-ocm/spec.md
type: task
ordinal: 24000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: done
  - at: '2027-01-01T12:12:13Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** the OCM components run again on the Hub and kind-olm, as
before they were parked (cf6b7e2), with no managed cluster yet: the
cluster-manager operator, submariner (broker and operator), csr-approver and
the policy framework. Everything they bring in is Synced/Healthy.

Asked for by a human on 2026-12-20 ("Bring back the empty state. Just ensure
workloads are not failing."). The OpenTofu joining wiring removed in 7bf092d
stays out: nothing joins yet. The `cluster` CMP sample stays out too (not OCM).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The parked entries are back in the `kind-helm`, `kind-olm` and `vind-helm` ApplicationSets; kind-olm gets the cluster-manager operator from OLM again (undoing olm-operators 04).
- [x] #2 ~~The policy framework, which could never sync, syncs.~~ Left off: it needs a running OCM hub, not the empty state (05).
- [x] #3 `tools/validate.sh` passes for each env.
- [x] #4 Live on kind-olm and the Hub: every app Synced/Healthy; the Hub's Baseline passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

2026-12-20 — Done. Back on all three envs: `registration-operator-hub`,
`submariner-operator`, `submariner-k8s-broker` and `csr-approver`; kind-olm
also subscribes to the cluster-manager operator (CSV v1.3.1) again. The
OpenTofu join wiring stays out, so the Hub's apply still waits for no broker
token. `tools/validate.sh` now renders git-hosted charts (csr-approver).

`ocm-policy-framework` is off the appsets with a note: after its namespace
and webhook cert were fixed, its propagator still exits with "no matches for
kind ManagedCluster" - only a `ClusterManager` brings the hub's APIs. Filed as
05, with the duplicate cluster-manager operators on kind-olm. Its four policy
CRDs, left behind on the running kind-olm by the prune, were deleted by hand.

Live: kind-olm 24/24 apps Synced/Healthy; the Hub (restarted for this) 25/25,
Baseline 20/20 right after the sync and again 5 minutes later, no pod stuck.
vind-helm checked statically only.

---
<!-- COMMENTS:END -->
