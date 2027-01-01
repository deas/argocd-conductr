---
id: ARGO-33
title: 'observability 04: Argo CD traces in Grafana on the Hub'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.655Z'
labels: []
milestone: m-7
dependencies: []
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 33000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** Argo CD's syncs show up as traces in the Hub's Grafana.
OpenTelemetry tracing runs on the Hub as a Trial: the upstream OpenTelemetry
Collector receives OTLP from Argo CD and sends it to Tempo, which Grafana
queries. This Ticket is the first, Hub-only slice; 07 brings kind-olm in
step and 08 writes the finding.

Traces only: logs stay with 06, which can later reuse this Collector (Loki 3
takes OTLP). Out of scope: Zipkin, the Aspire dashboard, Jaeger, Envoy
Gateway and Kargo as trace sources, auto-instrumenting an app, span-metrics
dashboards.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The OpenTelemetry Collector (its Helm chart, the `k8s` distribution image) is an element of the Hub's `appset-infra-helm.yaml`, with a pinned current chart version. It receives OTLP, adds Kubernetes metadata (`k8sattributes`) and exports to Tempo.
- [ ] #2 Tempo runs as a single binary from a maintained chart (Grafana has moved some charts to a community repo: check before picking one), on a small `standard` PVC with its `local` backend and about 48 hours of retention. It is an element of the same appset.
- [ ] #3 A `GrafanaDatasource` lets the operator-managed Grafana query Tempo.
- [ ] #4 Argo CD's API server, repo-server and application controller send traces to the Collector (`otlp.address` in the argo-cd chart values).
- [ ] #5 `make rehearsal` passes for kind-helm.
- [ ] #6 After a cold Hub rebuild the Collector and Tempo are Synced/Healthy and `make test` passes.
- [ ] #7 After a hard refresh of an app, Grafana shows its trace through the Tempo datasource, with spans from both repo-server and the application controller.
- [ ] #8 The Collector's and Tempo's CPU and memory use on the node is recorded in the Comments.
- [ ] #9 README's "Trials on the hub" list names the tracing pipeline.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — Triaged; nothing on the Hub yet.

2026-12-22 — Rewritten from the one-line idea ("Tracing (Zipkin / Tempo) +
OpenTelemetry sample; evaluate Aspire dashboard") after a grilling session
with the human: traces only; upstream Collector; Tempo in Grafana on a local
PVC with short retention; Argo CD as the only source; both flavors, checked
live on the Hub only; done means the ticket results plus a finding (08).
Split into 04, 07 and 08.

---
<!-- COMMENTS:END -->
