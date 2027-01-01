---
id: ARGO-35
title: 'observability 06: Logs pipeline: shipper → Loki → Grafana'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.888Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 35000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The Hub has no logs. Loki was taken off it (2026-12-20) because nothing
shipped logs to it and no Grafana could query it.

A pipeline worth putting back on the Hub has all three parts:

- a log shipper (e.g. Grafana Alloy) as a new component;
- Loki itself: `apps/infra/loki` already holds working chart-7.7.0 values
  (single binary, filesystem storage, no MinIO) — re-add the `loki` element
  to `appset-infra-helm.yaml` in every env;
- a Loki `GrafanaDatasource` for the operator-managed Grafana in
  `apps/infra/openshift-user-workload-monitoring`.

Dashboards for it (and cilium's hubble dashboards, switched off for the same
reason) must be `GrafanaDashboard` CRs: that Grafana does not read
`grafana_dashboard`-labelled ConfigMaps.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — Triaged.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:14Z by @claude

> Do you want logs back on the Hub? If yes: with Grafana Alloy now, or later through the OpenTelemetry Collector that observability 04 brings?
<!-- SECTION:QUESTIONS:END -->
