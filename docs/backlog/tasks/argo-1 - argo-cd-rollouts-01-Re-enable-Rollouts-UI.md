---
id: ARGO-1
title: 'argo-cd-rollouts 01: Re-enable Rollouts UI'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:05Z'
updated_date: '2027-01-01T12:12:11Z'
field_updated_at:
  content: '2027-01-01T12:12:11.720Z'
labels: []
milestone: m-0
dependencies:
  - ARGO-2
documentation:
  - docs/plans/argo-cd-rollouts/spec.md
type: task
ordinal: 1000
workflow_history:
  - at: '2027-01-01T12:12:05Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`server.enableRolloutsUI` is `false` in `apps/infra/argo-cd/envs/kind-olm/argocd-argocd.yaml` as a workaround for an upstream regression; catch up with upstream and re-enable once fixed.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:11Z

---

2026-12-20 — Blocked by 02: without Rollouts the UI has nothing to show. Only the
`kind-olm` ArgoCD CR has the toggle; the helm flavor configures no rollouts
extension at all.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:11Z by @claude

> Do you still want the Rollouts UI back on kind-olm, which is only checked statically now? If yes, an agent looks up whether the upstream regression is fixed and switches the UI on. If no, this is dropped.
<!-- SECTION:QUESTIONS:END -->
