# 10 — Shared Component pins are checked, not promised

Status: done — CI not yet seen running it (the Pull Request workflow runs on PRs and main)
Blocked by: none

**What to build:** a static check that fails when a Shared Component
(`CONTEXT.md`) is not pinned to the same exact version here and in
`flux-conductr`. Today the rule is kept by hand: flux-conductr's AGENTS.md
lists the Shared Components (cilium, kube-prometheus-stack, metrics-server,
Envoy Gateway, Gitea, the kind node image) and says they stay at this
repo's exact versions, a bump in one repo being a Ticket in the other.
Nothing checks it, and new ones (Kyverno, auth-security 02) join by memory.

This repo is the reference: flux-conductr follows its pins.

- [x] The list of Shared Components lives in one checked-in place in this
      repo, each with where its pin sits on both sides (appset element or
      `envs/*/app-*.yaml` here; `HelmRelease` / `.tool-versions` / tf
      there).
- [x] The check reads this repo's pins from the working tree and
      flux-conductr's from its `wip` on GitHub (no sibling checkout
      needed), and reports every mismatch with both versions.
- [x] Deciding the verdict is a pure function with table-driven unit tests
      (label `unit`); reading the pins is a thin shell around it.
- [x] A listed component that no longer exists on either side fails, so the
      list cannot go stale.
- [x] It runs in CI and in a worktree, and joins the Static checks in
      `docs/workflow.md` in the same commit.
- [x] Passes today, or each mismatch it finds is a Ticket in the repo that
      has to move.

## Comments

2026-12-22 — Filed from the grill-with-docs session that adopted Shared
Component into this repo's glossary; until then the term existed only in the
siblings.

2026-12-22 — `test/shared-components.yaml` lists cilium,
kube-prometheus-stack, metrics-server, Envoy Gateway, Gitea and the kind
node image, each side located by a yq expression or a regex.
`make shared-pins` (label `pins`) reads this working tree and
flux-conductr's `wip` from raw.githubusercontent.com; `EvaluateSharedPins`
is the pure verdict. All six match today. Proven failing on a planted
mismatch (`cilium: 1.20.5 here, 1.20.6 in deas/flux-conductr`) and a pin
that disappears (`kind node image: no pin found here`). It's a step in the
Pull Request workflow; `make test` leaves it out. Kyverno joins the list
when auth-security 02 brings it here.
