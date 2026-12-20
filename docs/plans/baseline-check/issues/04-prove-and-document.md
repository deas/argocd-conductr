# 04 — Prove the Baseline check on a fresh Hub and document it

Status: ready-for-agent
Blocked by: 02, 03

Spec: [baseline-check](../spec.md). Needs the Main checkout's live Hub
(rebuilds it) — not a Lane task.

## What to build

Show that the check does what the Baseline promises, then make it the
documented way to verify the Hub. Rebuild the Hub from scratch and run the
check. Then break the Baseline on purpose through git (e.g. an appset
element pinned to a chart version that doesn't exist), confirm the named
failure, and revert. Update the `make test` description in AGENTS.md and
README: it is the Hub's Baseline check, needs the Main checkout's live
cluster, and never runs from a Lane. Resolve `ci-testing` Ticket 02.

## Acceptance criteria

- [ ] `make cluster-down`, `make cluster-up`, `make test` passes within the default timeout; record the time it took in this Ticket's Answer.
- [ ] A deliberate Baseline break pushed to `wip` makes `make test` fail with a reason naming the broken Application; the break is reverted and `make test` passes again.
- [ ] AGENTS.md and README describe `make test` as the Hub's Baseline check, using the `CONTEXT.md` terms.
- [ ] `ci-testing` Ticket 02 is set to `done`, linking this Plan.
