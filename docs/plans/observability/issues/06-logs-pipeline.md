# 06 — Logs pipeline: shipper → Loki → Grafana

Status: ready-for-human
Blocked by: none

The Hub has no logs. Loki was taken off it (2026-12-20) because nothing
shipped logs to it and no Grafana could query it.

A pipeline worth putting back on the Hub has all three parts:

- a log shipper (e.g. Grafana Alloy) as a new component;
- Loki itself: `apps/infra/loki` already holds working chart-7.7.0 values
  (single binary, filesystem storage, no MinIO) — re-add the `loki` element
  to `appset-infra-helm.yaml` in every env;
- a Loki `GrafanaDatasource` for the operator-managed Grafana in
  `apps/infra/openshift-user-workload-monitoring`.

Dashboards for it (and cilium's hubble dashboards, switched off for the same
reason) must be `GrafanaDashboard` CRs: that Grafana does not read
`grafana_dashboard`-labelled ConfigMaps.

## Comments

2026-12-20 — Triaged.
