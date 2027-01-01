---
id: ARGO-4
title: 'argo-cd-rollouts 04: Canary traffic through the hub Gateway'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:05Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.047Z'
labels: []
milestone: m-0
dependencies:
  - ARGO-2
documentation:
  - docs/plans/argo-cd-rollouts/spec.md
type: task
ordinal: 4000
workflow_history:
  - at: '2027-01-01T12:12:05Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Shift the `orders` canary's traffic with the Gateway API instead of pod counts:
the Rollouts Gateway API traffic-router plugin weights an HTTPRoute on the
`hub` Gateway between a stable and a canary Service.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:11Z

---

2026-12-20 — Split out of 02. vind has no Gateway API and must not need one
for this (it is experimental; keep what it demands small), yet it renders
`orders-test` from the same `rendered` branch. Solve that first: e.g. a
Gateway-routed canary only in a stage vind does not run, or a per-cluster
choice outside the Rendered Config.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:12Z by @claude

> vind has no Gateway API, but it gets the same `orders` app. May the two differ: the Hub shifts canary traffic through the Gateway, and vind keeps shifting it by pod count?
<!-- SECTION:QUESTIONS:END -->
