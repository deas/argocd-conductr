---
id: ARGO-31
title: 'observability 02: Prometheus takes too long to come up'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.485Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 31000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Prometheus takes too long to come up — investigate.

Status before the conversion: wontfix — fine as is for now; no slow step found in Prometheus
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — On a fresh Hub, Prometheus was Ready about 5 minutes after the
apply. Needs a definition of "too long" (and on which cluster) to act on.

2026-12-20 — Measured on the cold Hub built at 11:43:06Z (node creation):
Argo CD created the app at 11:44:22, the operator was Ready at 11:45:19, the
Prometheus pod was created at 11:45:18 and Ready at 11:45:38. Inside the
container, "Starting Prometheus Server" → "Server is ready" took 0.1s (empty
WAL, rules load in ~35ms), and the first alert evaluations ran at 11:46:30. No
slow step in Prometheus itself; the ~2.5 minutes are cluster bootstrap and sync
order. The slow part may be elsewhere: dashboards stay sparse until `rate()`
windows fill (5m at a 30s scrape interval), and the Baseline waits for pending
alerts to clear (up to 20m).

2026-12-20 — Closed at the user's call: fine as is for now. Reopen with a
concrete symptom (which cluster, what looked slow).

---
<!-- COMMENTS:END -->
