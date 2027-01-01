---
id: ARGO-52
title: 'openshift 07: Verify the monitoring chart''s OpenShift branches'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.267Z'
labels: []
milestone: m-9
dependencies: []
documentation:
  - docs/plans/openshift/spec.md
type: task
ordinal: 52000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Collected from `TODO` tags removed by `tooling-dx` Ticket 04. The
`openshift-user-workload-monitoring` chart has OpenShift-only branches that
were never verified:

- `templates/grafana-grafana.yaml`: the empty `route.spec` should make the
  grafana-operator create a Route; it appeared not to.
- `templates/grafanadatasource-alertmanager.yaml`: the OpenShift URLs (the
  `.Values.openshift` branch) were flagged as wrong.

Status before the conversion: wontfix — parked
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Needs a `crc` cluster; OpenShift is a Target Platform outside the
Baseline.

2026-12-21 — Parked by a human: OpenShift is a secondary Target Platform now
(full cluster rebuild cycles are too slow). Reopen with `ready-for-human`
if OpenShift becomes a primary target again.

---
<!-- COMMENTS:END -->
