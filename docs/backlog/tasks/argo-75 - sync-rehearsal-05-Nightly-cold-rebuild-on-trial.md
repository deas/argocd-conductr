---
id: ARGO-75
title: 'sync-rehearsal 05: Nightly cold rebuild (on trial)'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.985Z'
labels: []
milestone: m-11
dependencies: []
documentation:
  - docs/plans/sync-rehearsal/spec.md
type: task
ordinal: 75000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [sync-rehearsal](../../plans/sync-rehearsal/spec.md).

**What to build:** a `systemd --user` timer rebuilds the Hub cold at 03:00
and runs the Baseline check, so runtime breaks surface within a day of
their commit, with nobody waiting on a rebuild. On trial: kept or dropped
after two weeks of nights.

Status before the conversion: ready-for-agent — building it is worktree work; installing and proving it is a human's, in the Main checkout
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The service and timer units live in `tools/`; `make nightly-install` installs and enables them for the Main checkout (03:00 local, `Persistent=false`).
- [ ] #2 The job runs only when the Main checkout is clean and on `wip`; otherwise it records `skipped` with the reason and touches nothing.
- [ ] #3 It runs `make cluster-down`, `make cluster-up`, `make test`, from the Main checkout (state, `tf/terraform.tfvars` and the sealed key never leave it).
- [ ] #4 It writes a one-line verdict — pass, fail (with the Baseline's report kept beside it), or skipped — with date and commit to a gitignored file.
- [ ] #5 `make nightly-status` prints the last verdict; `make cluster-up` and `make test` print a one-line warning when the last night failed or was skipped.
- [ ] #6 `docs/workflow.md` and AGENTS.md (Main checkout only, never from a worktree) name the new targets in the same commit.
- [ ] #7 Review point: after two weeks of nights, a comment here lists the verdicts and what they caught; a human keeps or drops it.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: @claude
created: 2027-01-01T12:12:18Z

---

Converted on 2027-01-01. `wip` is gone since 2026-12-24 (ADR 0002): where this says `wip`, read `main`.

---
<!-- COMMENTS:END -->
