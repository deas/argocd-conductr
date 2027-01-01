---
id: ARGO-3
title: 'argo-cd-rollouts 03: Argo CD RBAC / multi-tenancy'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:05Z'
updated_date: '2027-01-01T12:12:11Z'
field_updated_at:
  content: '2027-01-01T12:12:11.885Z'
labels: []
milestone: m-0
dependencies: []
documentation:
  - docs/plans/argo-cd-rollouts/spec.md
type: task
ordinal: 3000
workflow_history:
  - at: '2027-01-01T12:12:05Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Set up Argo CD RBAC and multi-tenancy.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:11Z

---

2026-12-20 — Triaged; only the `default` AppProject exists, no `policy.csv`.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:11Z by @claude

> Which teams or roles should Argo CD tell apart here, and what may each of them do? With that, an agent can write the AppProjects and the `policy.csv`. If there are none, this is dropped.
<!-- SECTION:QUESTIONS:END -->
