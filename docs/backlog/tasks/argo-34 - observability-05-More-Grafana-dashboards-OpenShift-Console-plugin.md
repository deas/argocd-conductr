---
id: ARGO-34
title: 'observability 05: More Grafana dashboards / OpenShift Console plugin'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.770Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 34000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
More Grafana dashboards / OpenShift Console plugin integration.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — Scope: Grafana dashboards only, as `GrafanaDashboard` CRs (the
operator-managed Grafana ignores labelled ConfigMaps). The OpenShift Console
plugin part moved to the `openshift` Plan (Ticket 05).

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:14Z by @claude

> Which dashboards do you miss? Name them and an agent adds them as `GrafanaDashboard` CRs. If none, this is dropped.
<!-- SECTION:QUESTIONS:END -->
