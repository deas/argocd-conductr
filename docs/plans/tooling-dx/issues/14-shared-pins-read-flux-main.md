# 14 — `make shared-pins` reads flux-conductr's `main`

Status: done
Blocked by: none

**Why:** flux-conductr adopts ADR 0002's decisions 1 and 2 (2026-12-24):
`main` becomes its only long-lived branch and its `wip` is deleted. Our
pin check (Ticket 10) read flux-conductr's `wip`, so it would fail once
that branch is gone. flux-conductr deletes `origin/wip` only after this
lands.

**What:**

- [x] `test/shared-components.yaml` has `siblingRef: main`, and its header
      comment names flux-conductr's `main`.
- [x] `docs/workflow.md` says the check reads flux-conductr's `main`.
- [x] `make shared-pins` passes against flux-conductr's `main`.

## Comments

2026-12-24: Asked for by the flux-conductr session on the user's
instruction. `make shared-pins` passed with `siblingRef: main` against
flux-conductr's `origin/main` (`2c797f5`, the squash of `wip@883b888`): its
pinned files sit at the same paths. The Makefile help and AGENTS.md
already name no branch of flux-conductr. flux-conductr's links to this
repo's `blob/main/…` resolve once this repo's `main` is pushed
(promotion-gitops 14).
