# 04 — Bring back OCM's empty state

Status: done
Blocked by: none

**What to build:** the OCM components run again on the Hub and kind-olm, as
before they were parked (cf6b7e2), with no managed cluster yet: the
cluster-manager operator, submariner (broker and operator), csr-approver and
the policy framework. Everything they bring in is Synced/Healthy.

Asked for by a human on 2026-12-20 ("Bring back the empty state. Just ensure
workloads are not failing."). The OpenTofu joining wiring removed in 7bf092d
stays out: nothing joins yet. The `cluster` CMP sample stays out too (not OCM).

- [x] The parked entries are back in the `kind-helm`, `kind-olm` and
      `vind-helm` ApplicationSets; kind-olm gets the cluster-manager operator
      from OLM again (undoing olm-operators 04).
- [x] ~~The policy framework, which could never sync, syncs.~~ Left off: it
      needs a running OCM hub, not the empty state (05).
- [x] `tools/validate.sh` passes for each env.
- [x] Live on kind-olm and the Hub: every app Synced/Healthy; the Hub's
      Baseline passes.

## Comments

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
