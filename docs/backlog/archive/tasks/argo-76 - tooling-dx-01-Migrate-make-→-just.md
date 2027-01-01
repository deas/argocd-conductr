---
id: ARGO-76
title: 'tooling-dx 01: Migrate make → just'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.045Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 76000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Migrate `make` → `just`; dedupe / modularize `Makefile` / `Justfile`.

Status before the conversion: wontfix — the Makefile stays the front door
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

2026-12-20 — wontfix: the root Makefile is the documented front door. Its cleanup is
Ticket 05.

---
<!-- COMMENTS:END -->
