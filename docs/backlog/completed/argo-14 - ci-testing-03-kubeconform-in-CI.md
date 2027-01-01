---
id: ARGO-14
title: 'ci-testing 03: kubeconform in CI'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.007Z'
labels: []
milestone: m-3
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 14000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`kubeconform` in CI.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

2026-12-20 — Done: `tools/validate.sh [env]` renders what each env's ApplicationSets
deploy (helm per element with the shared + class values, kustomize per misc
overlay, the argo-cd app) and kubeconforms it against the core and
datreeio CRD-catalog schemas. The `test` workflow runs it for kind-helm,
kind-olm and vind-helm. The old script was an unadapted Flux copy that
validated a non-existent `./clusters` and yq-parsed raw helm templates.

---
<!-- COMMENTS:END -->
