---
id: ARGO-30
title: 'observability 01: Prometheus-based sync-failure alerts'
status: done
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.429Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 30000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Prometheus-based sync-failure alerts (see Known Issues).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — Done: PrometheusRule `argocd-app-sync-alerts`
(`apps/infra/openshift-user-workload-monitoring`) defines `ArgoCDAppOutOfSync`;
verified evaluating on the Hub. Delivering it anywhere is Ticket 03.

---
<!-- COMMENTS:END -->
