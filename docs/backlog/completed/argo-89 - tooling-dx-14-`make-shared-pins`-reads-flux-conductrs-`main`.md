---
id: ARGO-89
title: 'tooling-dx 14: `make shared-pins` reads flux-conductr''s `main`'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:20Z'
field_updated_at:
  content: '2027-01-01T12:12:20.169Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 89000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
  - at: '2027-01-01T12:12:20Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**Why:** flux-conductr adopts ADR 0002's decisions 1 and 2 (2026-12-24):
`main` becomes its only long-lived branch and its `wip` is deleted. Our
pin check (Ticket 10) read flux-conductr's `wip`, so it would fail once
that branch is gone. flux-conductr deletes `origin/wip` only after this
lands.

**What:**
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `test/shared-components.yaml` has `siblingRef: main`, and its header comment names flux-conductr's `main`.
- [x] #2 `docs/workflow.md` says the check reads flux-conductr's `main`.
- [x] #3 `make shared-pins` passes against flux-conductr's `main`.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:20Z

---

2026-12-24: Asked for by the flux-conductr session on the user's
instruction. `make shared-pins` passed with `siblingRef: main` against
flux-conductr's `origin/main` (`2c797f5`, the squash of `wip@883b888`): its
pinned files sit at the same paths. The Makefile help and AGENTS.md
already name no branch of flux-conductr. flux-conductr's links to this
repo's `blob/main/…` resolve once this repo's `main` is pushed
(promotion-gitops 14).

---
<!-- COMMENTS:END -->
