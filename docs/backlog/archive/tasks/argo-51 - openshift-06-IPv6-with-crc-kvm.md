---
id: ARGO-51
title: 'openshift 06: IPv6 with crc / kvm'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.208Z'
labels: []
milestone: m-9
dependencies: []
documentation:
  - docs/plans/openshift/spec.md
type: task
ordinal: 51000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
IPv6 with `crc` / kvm.

Status before the conversion: wontfix — parked
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Moved from the `networking` Plan: only matters on OpenShift (`crc`).

2026-12-20 — Needs a `crc` cluster; OpenShift is a Target Platform outside the
Baseline.

2026-12-21 — Parked by a human: OpenShift is a secondary Target Platform now
(full cluster rebuild cycles are too slow). Reopen with `ready-for-human`
if OpenShift becomes a primary target again.

---
<!-- COMMENTS:END -->
