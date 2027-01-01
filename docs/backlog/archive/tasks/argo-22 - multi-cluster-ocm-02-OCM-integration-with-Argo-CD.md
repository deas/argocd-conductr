---
id: ARGO-22
title: 'multi-cluster-ocm 02: OCM integration with Argo CD'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.755Z'
labels: []
milestone: m-5
dependencies: []
documentation:
  - docs/plans/multi-cluster-ocm/spec.md
type: task
ordinal: 22000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
[OCM integration with Argo CD](https://open-cluster-management.io/docs/scenarios/integration-with-argocd/), [ocm solutions](https://github.com/open-cluster-management-io/ocm/tree/main/solutions).

Status before the conversion: wontfix — OCM dormant; multi-cluster is the Argo CD pull model
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

2026-12-20 — wontfix: multi-cluster here is the Argo CD pull model (Workload
Cluster runs its own Argo CD + Kargo shard); OCM was dormant on the Hub and
its components were taken off it. Code stays in `apps/infra/`; reopen to
revisit.

---
<!-- COMMENTS:END -->
