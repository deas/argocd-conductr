---
id: ARGO-36
title: 'observability 07: Tracing on kind-olm, in step with the Hub'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.951Z'
labels: []
milestone: m-7
dependencies:
  - ARGO-33
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 36000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** kind-olm gets the same tracing pipeline as the Hub (04),
so the two flavors stay in step. Its Argo CD is the operator's `ArgoCD` CR,
not the argo-cd chart, so turning tracing on works differently there.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The Collector and Tempo are elements of kind-olm's `appset-infra-helm.yaml` with the Hub's chart versions and the shared `envs/kind` values, and the Tempo `GrafanaDatasource` is there too.
- [ ] #2 kind-olm's `ArgoCD` CR sends the API server's, repo-server's and application controller's traces to the Collector. If the operator cannot set the OTLP address, the Comments record what it does offer, and no workaround is built.
- [ ] #3 `make rehearsal REHEARSAL_ENV=kind-olm` passes. No live check: kind-olm is checked statically.
<!-- AC:END -->
