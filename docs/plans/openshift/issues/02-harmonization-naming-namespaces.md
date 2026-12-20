# 02 — Improve OpenShift harmonization (naming / namespaces)

Status: ready-for-human
Blocked by: none

Improve OpenShift harmonization (naming / namespaces).

## Comments

2026-12-20 — Concrete scope: the Hub (kind) runs Grafana/Prometheus in
`openshift-user-workload-monitoring`, cert-manager's issuer secrets in
`openshift-operators` and the TLS issuer in `openshift-config`. Decide: keep
OpenShift's namespace names on kind (manifests identical across platforms)
or neutral names plus an OpenShift overlay. Record the answer as an ADR in
`docs/adr/` (hard to reverse, surprising without context). The `custom-ca`
parity fix (cert-manager `clusterResourceNamespace`) is one cost of today's
choice.
