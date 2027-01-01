---
id: ARGO-47
title: 'openshift 02: Improve OpenShift harmonization (naming / namespaces)'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.963Z'
labels: []
milestone: m-9
dependencies: []
documentation:
  - docs/plans/openshift/spec.md
type: task
ordinal: 47000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Improve OpenShift harmonization (naming / namespaces).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:15Z

---

2026-12-20 — Concrete scope: the Hub (kind) runs Grafana/Prometheus in
`openshift-user-workload-monitoring`, cert-manager's issuer secrets in
`openshift-operators` and the TLS issuer in `openshift-config`. Decide: keep
OpenShift's namespace names on kind (manifests identical across platforms)
or neutral names plus an OpenShift overlay. Record the answer as an ADR in
`docs/adr/` (hard to reverse, surprising without context). The `custom-ca`
parity fix (cert-manager `clusterResourceNamespace`) is one cost of today's
choice.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:15Z by @claude

> Should kind keep OpenShift's namespace names (one set of manifests for both platforms), or get neutral names plus an OpenShift overlay? An agent records the answer as an ADR.
<!-- SECTION:QUESTIONS:END -->
