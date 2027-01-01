---
id: ARGO-39
title: 'olm-operators 02: OLM-based OCM install requires hub registration-operator'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.125Z'
labels: []
milestone: m-8
dependencies: []
documentation:
  - docs/plans/olm-operators/spec.md
type: task
ordinal: 39000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
OLM-based OCM install still requires the [hub registration-operator](../../../../apps/infra/registration-operator-hub) — investigate why.

Status before the conversion: wontfix — OCM dormant; multi-cluster is the Argo CD pull model
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:15Z

---

2026-12-20 — wontfix: multi-cluster here is the Argo CD pull model (Workload
Cluster runs its own Argo CD + Kargo shard); OCM was dormant on the Hub and
its components were taken off it. Code stays in `apps/infra/`; reopen to
revisit.

---
<!-- COMMENTS:END -->
