# 01 — Drift guard: make targets named in the docs exist

Status: ready-for-agent
Blocked by: none

**What to build:** a cluster-free unit test that fails, naming the file and
the target, when the README, `AGENTS.md`, the Copilot instructions or any
top-level doc under `docs/` mention `make <target>` or `make -C tf <target>`
and that target is not a `##`-documented target of the root or the `tf/`
Makefile. Plans (`docs/plans/**`) are history and are not checked. It
guards today's docs first; fix any drift it turns up in the same Ticket.

- [ ] The test runs with the other cluster-free unit tests (label `unit`),
      so from any checkout and in CI.
- [ ] Renaming a documented target in a Makefile makes the test fail with
      the doc and target named; restoring it makes it pass.
- [ ] Variables and flags after a target (`make cluster-down CLUSTER=olm`,
      `make -n cluster-up`) are not mistaken for targets.
- [ ] It passes on the current docs, with any existing drift fixed.
