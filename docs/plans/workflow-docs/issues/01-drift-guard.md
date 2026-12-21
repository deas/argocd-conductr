# 01 — Drift guard: make targets named in the docs exist

Status: done
Blocked by: none

**What to build:** a cluster-free unit test that fails, naming the file and
the target, when the README, `AGENTS.md`, the Copilot instructions or any
top-level doc under `docs/` (findings aside) mention `make <target>` or `make -C tf <target>`
and that target is not a `##`-documented target of the root or the `tf/`
Makefile. Plans (`docs/plans/**`) are history and are not checked. It
guards today's docs first; fix any drift it turns up in the same Ticket.

- [x] The test runs with the other cluster-free unit tests (label `unit`),
      so from any checkout and in CI.
- [x] Renaming a documented target in a Makefile makes the test fail with
      the doc and target named; restoring it makes it pass.
- [x] Variables and flags after a target (`make cluster-down CLUSTER=olm`,
      `make -n cluster-up`) are not mistaken for targets.
- [x] It passes on the current docs, with any existing drift fixed.

## Comments

2026-12-21 — Done. The guard reads only code (inline spans, also across a
line break, and fenced blocks without shell comments), so prose like "make
it public" is not a mention. It found two: the README's "nested `make
apply`" meant `make -C tf apply` (fixed), and the Flux finding proposes a
`cluster-flux-up` that never existed. Findings, like Plans, are dated
records, so `docs/finding-*.md` is not checked (spec updated). Checked by
renaming `gitea-push` in the Makefile: the test failed naming AGENTS.md,
the README and the Kargo promotion doc; restored, it passes. `make lint`
is clean.

2026-12-21 — Correction: the "in CI" box was checked wrongly; no workflow
ran the unit tests. The Pull Request workflow now runs them (found while
writing the Static checks loop, workflow-docs 04).
