---
id: ARGO-79
title: 'tooling-dx 04: Resolve in-code TODO tags'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.228Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 79000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Resolve the in-code `TODO` tags (they carry context).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

2026-12-20 — Ready: the Hub's scope is settled (see CONTEXT.md, Core Component), so
each TODO can be resolved, turned into a Ticket, or deleted. Many refer to
components now off the Hub.

2026-12-20 — Done. Of ~55 tags:
- **Deleted** where they refer to parked or removed things: OCM/submariner
  (subctl bootstrap, cluster-manager, the commented submariner element, the
  OCM CSR approval block in `tf/main.tf`), loki (its ignoreDifferences), the
  removed non-OpenTofu install path (CNI warning, load-balancer login), and
  stale ones (Makefile naming/CA dupes, a dead values reference).
- **Turned into plain comments** where they explain a known limitation:
  argo-cd's Subscription health and CMP plugin (only the parked OCM
  `cluster` app uses it), the kind-olm ArgoCD CR's operator quirks, the
  gatekeeper transformer, the CI `act` note, tofu's cilium lookup and
  provider env vars.
- **Turned into Tickets**: `tooling-dx` 08 (the tofu module tidy-ups),
  `openshift` 07 (the monitoring chart's OpenShift branches), a comment on
  `openshift` 04 (auth patch as a helm hook); the kind-olm Rollouts UI note
  now points at `argo-cd-rollouts` 01.
- **Left**: tags inside off-Hub component directories (submariner-operator,
  velero, olmv1, frcdrn) - they come back with the Ticket that revives the
  component; historical docs; the generated `rendered/` seed; Go's
  `context.TODO()`. README's "TODO" section is now "Plans".
- The "diffs should be fixed upstream" TODO turned out to be fixed upstream:
  with sealed-secrets' ServiceMonitor ignoreDifferences removed, the Hub's
  sealed-secrets app stayed Synced through three reconciles with no
  self-heal sync, so the whole `templatePatch` is gone from all three envs.

---
<!-- COMMENTS:END -->
