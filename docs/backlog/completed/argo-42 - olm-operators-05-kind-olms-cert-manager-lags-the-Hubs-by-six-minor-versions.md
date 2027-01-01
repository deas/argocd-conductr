---
id: ARGO-42
title: 'olm-operators 05: kind-olm''s cert-manager lags the Hub''s by six minor versions'
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.421Z'
labels: []
milestone: m-8
dependencies: []
documentation:
  - docs/plans/olm-operators/spec.md
type: task
ordinal: 42000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
  - at: '2027-01-01T12:12:15Z'
    checked: {ac: [1]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** kind-olm runs a cert-manager close to the Hub's, or the
gap is an accepted part of the OLM flavor.

kind-olm gets cert-manager from OLM (`stable` channel on operatorhubio);
the Hub gets it from the jetstack chart. Seen on 2026-12-20: kind-olm runs
`cert-manager.v1.16.5`, the newest that channel offers, while the Hub pins
`v1.22.0`. Both flavors share the `kind` class overlays, so anything that
needs a newer cert-manager works on the Hub and fails only on kind-olm.

Options, for a human to pick:

1. Accept it: OLM is the point of the flavor, and the channel is what
   OpenShift users get. Document the gap.
2. Install cert-manager through the jetstack chart on kind-olm too, as the
   Hub does, and drop the OLM Subscription.
3. Use another catalog or channel that carries a current cert-manager.

Status before the conversion: done — option 1, accepted
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The chosen option is in place, and `tools/validate.sh kind-olm` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:15Z

---

2026-12-20 — Decided: option 1, accept it. Documented next to the
Subscription (the `operators` chart's `kind` values) and in AGENTS.md (the
kind-olm status paragraph): kind-olm's OLM operators follow their channels
and can trail the Hub's charts, so anything the flavors share must work on
both. Seen live the same day: every kind-olm app Synced/Healthy on
cert-manager v1.16.5.

---
<!-- COMMENTS:END -->
