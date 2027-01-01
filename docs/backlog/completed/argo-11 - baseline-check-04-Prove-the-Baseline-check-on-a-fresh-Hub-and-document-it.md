---
id: ARGO-11
title: 'baseline-check 04: Prove the Baseline check on a fresh Hub and document it'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.834Z'
labels: []
milestone: m-2
dependencies:
  - ARGO-9
  - ARGO-10
documentation:
  - docs/plans/baseline-check/spec.md
type: task
ordinal: 11000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:12Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [baseline-check](../../plans/baseline-check/spec.md). Needs the Main checkout's live Hub
(rebuilds it) — not a worktree task.

### What to build

Show that the check does what the Baseline promises, then make it the
documented way to verify the Hub. Rebuild the Hub from scratch and run the
check. Then break the Baseline on purpose through git (e.g. an appset
element pinned to a chart version that doesn't exist), confirm the named
failure, and revert. Update the `make test` description in AGENTS.md and
README: it is the Hub's Baseline check, needs the Main checkout's live
cluster, and never runs from a worktree. Resolve `ci-testing` Ticket 02.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `make cluster-down`, `make cluster-up`, `make test` passes within the default timeout; record the time it took in this Ticket's Answer.
- [x] #2 A deliberate Baseline break pushed to `wip` makes `make test` fail with a reason naming the broken Application; the break is reverted and `make test` passes again.
- [x] #3 AGENTS.md and README describe `make test` as the Hub's Baseline check, using the `CONTEXT.md` terms.
- [x] #4 `ci-testing` Ticket 02 is set to `done`, linking this Plan.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

### Answer

2026-12-20 — `make cluster-down`, `make cluster-up` (from `wip`), then
`make test` passed 180s after the apply finished, well within the default
20 minutes. Deliberate breaks pushed to `wip` failed `make test` with named
reasons, were reverted, and `make test` passed again, three times over:
a missing chart version (01: `Application argocd/metrics-server is
Unknown/Healthy`), an always-firing rule (02: `alert BaselineProbe is firing
(job=baseline-probe)`) and a missing image (03: `Application
argocd/metrics-server is Synced/Progressing` with the `ErrImagePull` pod as
evidence). README and AGENTS.md now describe `make test` as the Hub's
Baseline check.

Open follow-up (not a blocker): an `Unknown` sync status carries its cause
(e.g. the missing chart version) in the Application's conditions, which the
report does not show yet.

---
<!-- COMMENTS:END -->
