---
id: ARGO-55
title: 'promotion-gitops 03: Proper cascaded removal'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.572Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 55000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Proper cascaded removal (Argo CD torn down last; likely involves OpenTofu).

Status before the conversion: wontfix — not needed on kind
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — wontfix on kind: `make cluster-down` deletes the node then the state,
and removing apps cascades cleanly via `resources-finalizer` (verified when
loki, OCM and others came off the Hub). Reopen if vind or an external cluster
needs an ordered teardown.

---
<!-- COMMENTS:END -->
