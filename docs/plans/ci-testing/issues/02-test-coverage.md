# 02 — Improve unit / integration test coverage

Status: done
Blocked by: none

Improve unit / integration test coverage — first: an executable Baseline check.

## Comments

2026-12-20 — Re-scoped to the Baseline check (see CONTEXT.md): a Ginkgo test in
`test/` that asserts, against a live Hub, every Argo CD Application is
Synced + Healthy and no Prometheus alert fires except `Watchdog`; run with
`make test` after `make cluster-up`. Replaces the manual snapshots. Needs a
live cluster, so not a worktree task.

2026-12-20 — Specced as the `baseline-check` Plan
([spec](../../baseline-check/spec.md), ready-for-agent). This Ticket is resolved
when that ships.

2026-12-20 — Done: the [baseline-check](../../baseline-check/spec.md) Plan
shipped; `make test` is the Hub's Baseline check.
