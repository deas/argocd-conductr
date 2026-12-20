# 07 — Verify the monitoring chart's OpenShift branches

Status: ready-for-human
Blocked by: none

Collected from `TODO` tags removed by `tooling-dx` Ticket 04. The
`openshift-user-workload-monitoring` chart has OpenShift-only branches that
were never verified:

- `templates/grafana-grafana.yaml`: the empty `route.spec` should make the
  grafana-operator create a Route; it appeared not to.
- `templates/grafanadatasource-alertmanager.yaml`: the OpenShift URLs (the
  `.Values.openshift` branch) were flagged as wrong.

## Comments

2026-12-20 — Needs a `crc` cluster; OpenShift is a Target Platform outside the
Baseline.
