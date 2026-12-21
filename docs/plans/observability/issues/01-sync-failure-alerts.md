# 01 — Prometheus-based sync-failure alerts

Status: done
Blocked by: none

Prometheus-based sync-failure alerts (see Known Issues).

## Comments

2026-12-20 — Done: PrometheusRule `argocd-app-sync-alerts`
(`apps/infra/openshift-user-workload-monitoring`) defines `ArgoCDAppOutOfSync`;
verified evaluating on the Hub. Delivering it anywhere is Ticket 03.
