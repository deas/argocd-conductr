---
id: ARGO-73
title: 'sync-rehearsal 03: CI rehearses every Env; kubeconform retires'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.797Z'
labels: []
milestone: m-11
dependencies:
  - ARGO-72
documentation:
  - docs/plans/sync-rehearsal/spec.md
type: task
ordinal: 73000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [sync-rehearsal](../../plans/sync-rehearsal/spec.md). Worktree-safe.

**What to build:** CI runs the Sync Rehearsal for kind-helm, kind-olm,
vind-helm and workload in place of kubeconform, in one change so no gap
opens.

Status before the conversion: done — CI not yet seen passing (needs a push)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The `test` workflow rehearses all four Envs; a failure fails the job.
- [x] #2 kubeconform, the CRD catalog URL and `-ignore-missing-schemas` are gone from `validate.sh` and `.tool-versions`; `validate.sh` only renders (renamed if that reads better, with every caller and doc updated).
- [x] #3 `docs/workflow.md` (Static checks), AGENTS.md (what a worktree runs) and README name the Rehearsal instead of kubeconform, in the same commit.
- [ ] #4 CI passes on the change.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-22 — `tools/validate.sh` is now `tools/render-env.sh <env> <dir>`:
it only renders, and the render directory is required. kubeconform left
`.tool-versions`, the script and the old `.github/actions/tools` (unused
but by this workflow, removed). The `test` workflow runs `make rehearsal`
per Env in a matrix; both workflows' mise moved from 2024.10.0 to
2026.12.14, which the `github:` envtest pin needs. Open Tickets' acceptance
criteria name `make rehearsal` now. All four Envs pass locally; CI passing
is the last box.

---
<!-- COMMENTS:END -->
