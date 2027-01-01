---
id: ARGO-26
title: 'multi-cluster-ocm 07: OCM off the Hub'
status: done
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.156Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/multi-cluster-ocm/spec.md
type: task
ordinal: 26000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: done
  - at: '2027-01-01T12:12:14Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** the Hub (and vind-helm, which mirrors it) runs no OCM:
no `registration-operator-hub`, `submariner-operator`,
`submariner-k8s-broker` or `csr-approver`. kind-olm keeps OCM's empty state.

Asked for by a human on 2026-12-21 ("Can we just remove ocm from the hub?",
scope "Hub + vind-helm").
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The four apps are gone from the `kind-helm` and `vind-helm` appsets.
- [x] #2 `tools/validate.sh` passes for kind-helm, kind-olm and vind-helm.
- [x] #3 On the Hub, Argo CD pruned them; every app Synced/Healthy, the Baseline passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

- 2026-12-21, @claude: Argo CD pruned the four apps, but not the Submariner
  the setup job had created outside Argo CD: its gateway, route agent and
  lighthouse kept running, with the node's `vx-submariner` / `vxlan-tunnel`
  links, routing rules and a CoreDNS `clusterset.local` forward. Only its
  operator could clean that up, and it was gone. A human chose to rebuild the
  Hub (`make cluster-down`, `make cluster-up`): 21/21 apps Synced/Healthy,
  the Baseline passes, no OCM or Submariner namespace, CRD, link or CoreDNS
  entry. A vind cluster with older state would need the same.
- Left as is: `tf/main.tf` labels every kind node `submariner.io/gateway=true`
  (inert without Submariner; kind-olm still uses it).
- Lesson for removing Submariner anywhere: delete the Submariner (and
  ServiceDiscovery) while the operator still runs, then remove the apps.

---
<!-- COMMENTS:END -->
