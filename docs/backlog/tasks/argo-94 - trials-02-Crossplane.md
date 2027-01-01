---
id: ARGO-94
title: 'trials 02: Crossplane'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:20Z'
field_updated_at:
  content: '2027-01-01T12:12:20.799Z'
labels: []
milestone: m-13
dependencies: []
documentation:
  - docs/plans/trials/spec.md
type: task
ordinal: 94000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Crossplane.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:20Z

---

2026-12-20 — Goal: one Composition on the Hub (e.g. via provider-kubernetes) that
provisions resources from a claim, synced by Argo CD. crossplane comes off the
Hub until this is claimed; re-add its `appName: crossplane` element to
`appset-infra-helm.yaml` in every env when you start.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:20Z by @claude

> Do you still want to try Crossplane? If yes, an agent builds the one Composition from the comments as a Trial on the Hub. If no, this is dropped.
<!-- SECTION:QUESTIONS:END -->
