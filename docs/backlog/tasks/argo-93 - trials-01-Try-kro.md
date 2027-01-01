---
id: ARGO-93
title: 'trials 01: Try kro'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:20Z'
field_updated_at:
  content: '2027-01-01T12:12:20.672Z'
labels: []
milestone: m-13
dependencies: []
documentation:
  - docs/plans/trials/spec.md
type: task
ordinal: 93000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Try [kro](https://kro.io).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:20Z

---

2026-12-20 — Goal: one ResourceGraphDefinition on the Hub (e.g. a web app:
Deployment + Service + Ingress) plus an instance of it, both synced by Argo CD.
kro comes off the Hub until this is claimed; re-add its `appName: kro`
element to `appset-infra-helm.yaml` in every env when you start.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:20Z by @claude

> Do you still want to try kro? If yes, an agent builds the one ResourceGraphDefinition from the comments as a Trial on the Hub. If no, this is dropped.
<!-- SECTION:QUESTIONS:END -->
