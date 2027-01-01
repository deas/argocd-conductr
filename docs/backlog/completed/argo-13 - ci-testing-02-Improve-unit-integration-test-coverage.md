---
id: ARGO-13
title: 'ci-testing 02: Improve unit / integration test coverage'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.949Z'
labels: []
milestone: m-3
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 13000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Improve unit / integration test coverage — first: an executable Baseline check.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

2026-12-20 — Re-scoped to the Baseline check (see CONTEXT.md): a Ginkgo test in
`test/` that asserts, against a live Hub, every Argo CD Application is
Synced + Healthy and no Prometheus alert fires except `Watchdog`; run with
`make test` after `make cluster-up`. Replaces the manual snapshots. Needs a
live cluster, so not a worktree task.

2026-12-20 — Specced as the `baseline-check` Plan
([spec](../../plans/baseline-check/spec.md), ready-for-agent). This Ticket is resolved
when that ships.

2026-12-20 — Done: the [baseline-check](../../plans/baseline-check/spec.md) Plan
shipped; `make test` is the Hub's Baseline check.

---
<!-- COMMENTS:END -->
