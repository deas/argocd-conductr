---
id: ARGO-61
title: 'promotion-gitops 09: Fail when the tracked-branch pins do not match the branch'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:17Z'
field_updated_at:
  content: '2027-01-01T12:12:17.247Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 61000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:17Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a static check that fails when a long-lived branch
(`main` or `wip`) carries pins for the other branch, so a raw `wip` → `main`
merge cannot reach a cluster silently.

The branch a cluster tracks is written into the content. The root app
manages itself (`envs/<env>/app-root.yaml` lives under the path it syncs),
so a Hub on `main` that syncs a merge from `wip` re-points itself and every
appset back to `wip`. Nothing fails; the Hub just drifts to the other branch.

The tracked-branch pins are the values `make set-gitops-rev` moves, plus
the places it does not reach:

- `revision:` / `targetRevision:` under `envs/**` equal to the tracked
  branch (today `wip`). Chart versions, `rendered` and `stage/*` are other
  pins and stay out of scope.
- `targetRevision:` in `envs/app-root.tmpl.yaml`.
- The Warehouse `branch:` subscriptions in `assets/kargo/manifest-kargo.yaml`.

On `main` and `wip`, every one of them must name that branch. Other
branches, including worktrees (`feature-*`), skip the check: they inherit `wip`'s
pins on purpose.

Shape: a cluster-free unit test (label `unit`) in `test/`, so CI's existing
`go test ./test -ginkgo.label-filter=unit` step runs it. It takes the branch
from `GITHUB_REF_NAME` or `GITHUB_BASE_REF` in CI (a PR into `main` is checked
against `main`), and from `git rev-parse --abbrev-ref HEAD` locally.

When ticket 10 lands, the pins it removes leave this check with nothing to
compare. Then narrow it to "no `main`/`wip` literal remains in those
places" rather than delete it.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The test fails on a `main` checkout that has `wip` pins (show it with a scratch branch named `main` in a temp clone, or a table test over fixtures), and passes on today's `wip`.
- [x] #2 It skips with a clear message on any other branch.
- [x] #3 A PR into `main` is checked against `main`.
- [x] #4 `docs/workflow.md` (Static checks) mentions it.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:17Z

---

2026-12-21: `test/tracked_branch.go` and `tracked_branch_test.go`. It finds
the 43 pins `make set-gitops-rev` moves, commented-out ones included (two
on kind-olm), and passes on `wip`. With `GITHUB_REF_NAME=main` it lists all
43 with file and line, and with `feature-x` it skips. A table test covers
the branch choice (PR target, push, checkout). In a scratch clone, `main`
after `make squash-to-main` passes it.

---
<!-- COMMENTS:END -->
