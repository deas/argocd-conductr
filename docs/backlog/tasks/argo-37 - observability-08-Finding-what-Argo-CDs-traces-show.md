---
id: ARGO-37
title: 'observability 08: Finding: what Argo CD''s traces show'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.010Z'
labels: []
milestone: m-7
dependencies:
  - ARGO-33
documentation:
  - docs/plans/observability/spec.md
type: task
ordinal: 37000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a finding, `docs/finding-argocd-tracing.md`, that reads
the traces of a cold Hub rebuild and says what they teach. Cold starts and
slow syncs are the Hub's known pain point; this is the payoff of 04.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The traces come from a cold Hub rebuild with 04's pipeline running.
- [ ] #2 The finding names the slowest syncs at cold start and, within them, the slowest steps (git fetch, helm and kustomize rendering, apply), with the spans or Grafana queries that show it.
- [ ] #3 It records the pipeline's overhead (from 04's numbers or a new measurement).
- [ ] #4 It says whether tracing should graduate to Core Component, and lists the next Tickets worth writing (e.g. Envoy Gateway as a source, an auto-instrumented app, logs through the same Collector), without writing them.
<!-- AC:END -->
