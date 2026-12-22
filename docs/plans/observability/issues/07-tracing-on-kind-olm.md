# 07 — Tracing on kind-olm, in step with the Hub

Status: ready-for-agent
Blocked by: 04

**What to build:** kind-olm gets the same tracing pipeline as the Hub (04),
so the two flavors stay in step. Its Argo CD is the operator's `ArgoCD` CR,
not the argo-cd chart, so turning tracing on works differently there.

- [ ] The Collector and Tempo are elements of kind-olm's
      `appset-infra-helm.yaml` with the Hub's chart versions and the shared
      `envs/kind` values, and the Tempo `GrafanaDatasource` is there too.
- [ ] kind-olm's `ArgoCD` CR sends the API server's, repo-server's and
      application controller's traces to the Collector. If the operator
      cannot set the OTLP address, the Comments record what it does offer,
      and no workaround is built.
- [ ] `make rehearsal REHEARSAL_ENV=kind-olm` passes. No live check: kind-olm is
      checked statically.

## Comments
