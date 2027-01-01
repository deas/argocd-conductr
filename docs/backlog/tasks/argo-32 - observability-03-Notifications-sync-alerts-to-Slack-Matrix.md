---
id: ARGO-32
title: 'observability 03: Notifications: sync alerts to Slack / Matrix'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.594Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 32000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Notifications: sync alerts to Slack / Matrix.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — State on the Hub:
- Slack half is wired: Argo CD notifications controller runs with
  `service.slack` and templates; the `slack-token` SealedSecret decrypts.
- Matrix half goes through `apps/infra/monitoring-webhook`, which was taken off
  the Hub because nothing reached it: its AlertmanagerConfig template checks
  `monitoring.coreos.com/v1alpha/AlertmanagerConfig` (should be `v1alpha1`),
  so it never rendered. Also needs kube-prometheus-stack's
  `alertmanagerConfigSelector` to select it, and a Matrix receiver secret.
  Re-add the `monitoring-webhook` element to `appset-infra-helm-local.yaml`
  in every env when you start.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:14Z by @claude

> Where should sync alerts go: Slack, Matrix or both? Slack is wired already. Matrix also needs a receiver secret that you seal.
<!-- SECTION:QUESTIONS:END -->
