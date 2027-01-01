---
id: ARGO-43
title: >-
  olm-operators 06: The argo-cd-operator `kind` overlay names a file that does
  not exist
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.537Z'
labels: []
milestone: m-8
dependencies: []
documentation:
  - docs/plans/olm-operators/spec.md
type: task
ordinal: 43000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
  - at: '2027-01-01T12:12:15Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** `apps/infra/argo-cd-operator` has no overlay that fails to
build.

Its `envs/kind` kustomization lists `klusterlet-klusterlet.yaml` (an OCM
leftover), which is not in the repo, so `kustomize build` of that overlay
fails. Nothing reads the overlay: tofu installs the operator from `base/`
only (`tf/main.tf`, module `argocd_olm`), and no ApplicationSet points at
the component.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The overlay is deleted, or builds; nothing else referenced it.
- [x] #2 `tools/validate.sh kind-olm` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:15Z

---

2026-12-20 — Done: deleted `envs/`, the overlay's only folder. No file,
ApplicationSet or tofu module referenced it; the ApplicationSets list their
components by name and `argo-cd-operator` is not one. `base/` still builds,
and `tools/validate.sh` passes for kind-olm and kind-helm. Nothing deployed
changes, so no live check was needed.

---
<!-- COMMENTS:END -->
