---
id: ARGO-97
title: 'trials 05: Try Flux as an alternative GitOps engine'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:11Z'
updated_date: '2027-01-01T12:12:21Z'
field_updated_at:
  content: '2027-01-01T12:12:21.116Z'
labels: []
milestone: m-13
dependencies: []
documentation:
  - docs/plans/trials/spec.md
type: task
ordinal: 97000
workflow_history:
  - at: '2027-01-01T12:12:11Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spike [Flux](https://fluxcd.io) alongside Argo CD. Research and full mapping in
[docs/finding-flux-as-argo-cd-alternative.md](../../finding-flux-as-argo-cd-alternative.md)
— the layout plays (this repo has `flux-conductr` ancestry), so the shape would
be a new `envs/kind-flux` bootstrap flavor rather than a fork.

**Do this first, before anything else in the port:** take a remote-chart
component such as `metrics-server` end-to-end in a throwaway `kind-flux` env and settle the one open question —
how to feed a remote Helm chart our two values overlays
(`apps/infra/<component>/values.yaml` + `envs/kind/values.yaml`), since Flux
`HelmRelease` has no equivalent to Argo CD's multi-source `$values`
([helm-controller#814](https://github.com/fluxcd/helm-controller/issues/814)).

Candidates to compare in the spike:

1. `ArtifactGenerator` + `ExternalArtifact` with `strategy: Merge` — closest to
   current behaviour, but beta (`source.extensions.fluxcd.io/v1beta1`) and needs
   the source-watcher extension controller.
2. `configMapGenerator` + `HelmRelease.spec.valuesFrom` — GA and boring, costs a
   ConfigMap per component plus explicit overlay ordering.

The answer decides whether the `values.yaml` + `envs/<class>/values.yaml`
overlay model survives the port or `apps/infra/` has to be restructured.
Everything else is mechanical.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:21Z

---

2026-12-20 — Triaged; needs a running cluster, so a human runs it (not a worktree).

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:21Z by @claude

> The sibling repo `flux-conductr` runs Flux. Does it answer this spike, so that this can be dropped?
<!-- SECTION:QUESTIONS:END -->
