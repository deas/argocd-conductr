---
id: ARGO-5
title: 'argo-cd-rollouts 05: Blue-green deployments via Argo Rollouts'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:05Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.103Z'
labels: []
milestone: m-0
dependencies: []
documentation:
  - docs/plans/argo-cd-rollouts/spec.md
type: task
ordinal: 5000
workflow_history:
  - at: '2027-01-01T12:12:05Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** an `orders` stage that rolls out blue-green: the new
version comes up beside the old one, behind a preview Service, and traffic
switches over in one step once it is promoted.

Split out of 02, which built the canary only. A Rollout has one strategy, so
blue-green needs its own Rollout, e.g. in a different stage than `test`.
Which stage, and whether to build this at all, is to be decided. Until then
`orders` stays canary-only.

Status before the conversion: ready-for-human — tbd
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A human has decided whether to build this, and in which stage.
<!-- AC:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:12Z by @claude

> Should blue-green be built at all? Since ADR 0002 `orders` is one app on one overlay, so it would need a Rollout of its own. If yes, say for which app. If no, this is dropped.
<!-- SECTION:QUESTIONS:END -->
