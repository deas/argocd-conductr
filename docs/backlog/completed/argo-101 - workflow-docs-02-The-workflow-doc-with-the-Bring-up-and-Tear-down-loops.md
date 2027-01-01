---
id: ARGO-101
title: 'workflow-docs 02: The workflow doc, with the Bring up and Tear down loops'
status: done
assignee: []
created_date: '2027-01-01T12:12:11Z'
updated_date: '2027-01-01T12:12:21Z'
field_updated_at:
  content: '2027-01-01T12:12:21.777Z'
labels: []
milestone: m-14
dependencies:
  - ARGO-100
documentation:
  - docs/plans/workflow-docs/spec.md
type: task
ordinal: 101000
workflow_history:
  - at: '2027-01-01T12:12:11Z'
    status: done
  - at: '2027-01-01T12:12:21Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** `docs/workflow.md` exists and a reader can bring up and
tear down every supported cluster from it. Each loop has the shape from the
spec: Purpose, Steps, Acts on, Main checkout only, Needs, Done when, and an
optional see-also.

- Bring up: the Hub (`cluster-up` then `test`), with the variants kind-olm,
  the Workload Cluster plus `kargo-connect`, and vind (experimental).
- Tear down: `cluster-down` with its `CLUSTER=` choices, and `vind-down`.

The README's Usage section becomes a short quickstart (bring up, check the
Baseline, push a change to the Git server, tear down) plus a link; the
detail it holds today (Baseline check, tofu workspaces, the per-checkout
Argo CD port, `make -n`) moves into Bring up. The glossary terms Main
checkout, Tracked branch, Git server and Change loop landed with the Plan.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Both loops follow the spec's shape and use the glossary's terms; neither names the maintainer's worktree tooling.
- [x] #2 The README quickstart links to the doc; nothing it dropped is lost.
- [x] #3 The drift guard (01) passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:21Z

---

2026-12-21 — Done. `docs/workflow.md` explains the loop fields once, then
has Bring up (the Hub with its how-it-works notes, the `make test` details,
the `make -n` caveat, and a variants table for kind-olm, the Workload
Cluster and vind) and Tear down (all four teardowns). The README's Usage
section is a five-line quickstart and a link; its Baseline, workspace,
port, vind and `make -n` paragraphs moved into Bring up, and the deploy-key
note stayed. The drift guard and the unit tests pass, and the doc's links resolve.

---
<!-- COMMENTS:END -->
