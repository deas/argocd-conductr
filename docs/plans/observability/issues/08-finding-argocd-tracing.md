# 08 — Finding: what Argo CD's traces show

Status: ready-for-agent
Blocked by: 04

**What to build:** a finding, `docs/finding-argocd-tracing.md`, that reads
the traces of a cold Hub rebuild and says what they teach. Cold starts and
slow syncs are the Hub's known pain point; this is the payoff of 04.

- [ ] The traces come from a cold Hub rebuild with 04's pipeline running.
- [ ] The finding names the slowest syncs at cold start and, within them,
      the slowest steps (git fetch, helm and kustomize rendering, apply),
      with the spans or Grafana queries that show it.
- [ ] It records the pipeline's overhead (from 04's numbers or a new
      measurement).
- [ ] It says whether tracing should graduate to Core Component, and lists
      the next Tickets worth writing (e.g. Envoy Gateway as a source, an
      auto-instrumented app, logs through the same Collector), without
      writing them.

## Comments
