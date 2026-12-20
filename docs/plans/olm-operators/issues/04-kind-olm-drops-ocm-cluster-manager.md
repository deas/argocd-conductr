# 04 — kind-olm still installs OCM's cluster-manager operator

Status: ready-for-agent
Blocked by: none

**What to build:** kind-olm installs no OCM operator, in step with the Hub,
where OCM was parked on 2026-12-20.

The `operators` app (kind-olm only) still subscribes to `cluster-manager`
from the `stable` channel of operatorhubio. Seen live on 2026-12-20:
`cluster-manager.v1.3.1` Succeeded in `openshift-operators`, managing
nothing. The subscription list lives in the shared `kind` class values of
the `operators` chart.

- [ ] The `cluster-manager` Subscription is gone from the `operators` values,
      with a note that OCM is parked (see multi-cluster-ocm).
- [ ] `tools/validate.sh kind-olm` passes.
- [ ] Live, if kind-olm is up: no `cluster-manager` CSV, every app Synced/Healthy.
