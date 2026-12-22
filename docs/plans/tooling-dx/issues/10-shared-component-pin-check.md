# 10 — Shared Component pins are checked, not promised

Status: ready-for-agent
Blocked by: none

**What to build:** a static check that fails when a Shared Component
(`CONTEXT.md`) is not pinned to the same exact version here and in
`flux-conductr`. Today the rule is kept by hand: flux-conductr's AGENTS.md
lists the Shared Components (cilium, kube-prometheus-stack, metrics-server,
Envoy Gateway, Gitea, the kind node image) and says they stay at this
repo's exact versions, a bump in one repo being a Ticket in the other.
Nothing checks it, and new ones (Kyverno, auth-security 02) join by memory.

This repo is the reference: flux-conductr follows its pins.

- [ ] The list of Shared Components lives in one checked-in place in this
      repo, each with where its pin sits on both sides (appset element or
      `envs/*/app-*.yaml` here; `HelmRelease` / `.tool-versions` / tf
      there).
- [ ] The check reads this repo's pins from the working tree and
      flux-conductr's from its `wip` on GitHub (no sibling checkout
      needed), and reports every mismatch with both versions.
- [ ] Deciding the verdict is a pure function with table-driven unit tests
      (label `unit`); reading the pins is a thin shell around it.
- [ ] A listed component that no longer exists on either side fails, so the
      list cannot go stale.
- [ ] It runs in CI and in a Lane, and joins the Static checks in
      `docs/workflow.md` in the same commit.
- [ ] Passes today, or each mismatch it finds is a Ticket in the repo that
      has to move.

## Comments

2026-12-22 — Filed from the grill-with-docs session that adopted Shared
Component into this repo's glossary; until then the term existed only in the
siblings.
