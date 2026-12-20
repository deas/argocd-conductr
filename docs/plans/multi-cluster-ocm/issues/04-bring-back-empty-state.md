# 04 — Bring back OCM's empty state

Status: claimed @claude
Blocked by: none

**What to build:** the OCM components run again on the Hub and kind-olm, as
before they were parked (aedc814), with no managed cluster yet: the
cluster-manager operator, submariner (broker and operator), csr-approver and
the policy framework. Everything they bring in is Synced/Healthy.

Asked for by a human on 2026-12-20 ("Bring back the empty state. Just ensure
workloads are not failing."). The OpenTofu joining wiring removed in bd38675
stays out: nothing joins yet. The `cluster` CMP sample stays out too (not OCM).

- [ ] The parked entries are back in the `kind-helm`, `kind-olm` and
      `vind-helm` ApplicationSets; kind-olm gets the cluster-manager operator
      from OLM again (undoing olm-operators 04).
- [ ] The policy framework, which could never sync, syncs.
- [ ] `tools/validate.sh` passes for each env.
- [ ] Live on kind-olm and the Hub: every app Synced/Healthy; the Hub's
      Baseline passes.
