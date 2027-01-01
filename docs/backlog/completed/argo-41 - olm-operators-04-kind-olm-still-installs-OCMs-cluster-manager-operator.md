---
id: ARGO-41
title: 'olm-operators 04: kind-olm still installs OCM''s cluster-manager operator'
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.300Z'
labels: []
milestone: m-8
dependencies: []
documentation:
  - docs/plans/olm-operators/spec.md
type: task
ordinal: 41000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
  - at: '2027-01-01T12:12:15Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** kind-olm installs no OCM operator, in step with the Hub,
where OCM was parked on 2026-12-20.

The `operators` app (kind-olm only) still subscribes to `cluster-manager`
from the `stable` channel of operatorhubio. Seen live on 2026-12-20:
`cluster-manager.v1.3.1` Succeeded in `openshift-operators`, managing
nothing. The subscription list lives in the shared `kind` class values of
the `operators` chart.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The `cluster-manager` Subscription is gone from the `operators` values, with a note that OCM is parked (see multi-cluster-ocm).
- [x] #2 `tools/validate.sh kind-olm` passes.
- [x] #3 Live, if kind-olm is up: no `cluster-manager` CSV, every app Synced/Healthy.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:15Z

---

2026-12-20 — Done: the Subscription is gone from the `operators` values.
Checked live on kind-olm: Argo CD pruned the Subscription. OLM leaves the
CSV of a deleted Subscription in place, so on this running cluster
`cluster-manager.v1.3.1` was deleted by hand; a fresh kind-olm never gets
it. Its CRD `clustermanagers.operator.open-cluster-management.io` stays,
with no instances, as OLM leaves CRDs. Every app Synced/Healthy afterwards.
The prune waited for a hard refresh: kind-olm's Gitea push hook does not
reach Argo CD (git-server 04).

---
<!-- COMMENTS:END -->
