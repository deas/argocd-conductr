# 04 — Prove the Baseline check on a fresh Hub and document it

Status: done
Blocked by: 02, 03

Spec: [baseline-check](../spec.md). Needs the Main checkout's live Hub
(rebuilds it) — not a worktree task.

## What to build

Show that the check does what the Baseline promises, then make it the
documented way to verify the Hub. Rebuild the Hub from scratch and run the
check. Then break the Baseline on purpose through git (e.g. an appset
element pinned to a chart version that doesn't exist), confirm the named
failure, and revert. Update the `make test` description in AGENTS.md and
README: it is the Hub's Baseline check, needs the Main checkout's live
cluster, and never runs from a worktree. Resolve `ci-testing` Ticket 02.

## Acceptance criteria

- [x] `make cluster-down`, `make cluster-up`, `make test` passes within the default timeout; record the time it took in this Ticket's Answer.
- [x] A deliberate Baseline break pushed to `wip` makes `make test` fail with a reason naming the broken Application; the break is reverted and `make test` passes again.
- [x] AGENTS.md and README describe `make test` as the Hub's Baseline check, using the `CONTEXT.md` terms.
- [x] `ci-testing` Ticket 02 is set to `done`, linking this Plan.

## Answer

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
