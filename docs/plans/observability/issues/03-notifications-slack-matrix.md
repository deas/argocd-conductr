# 03 — Notifications: sync alerts to Slack / Matrix

Status: ready-for-human
Blocked by: none

Notifications: sync alerts to Slack / Matrix.

## Comments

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
