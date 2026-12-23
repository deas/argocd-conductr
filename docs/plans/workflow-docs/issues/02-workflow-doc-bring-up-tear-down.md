# 02 — The workflow doc, with the Bring up and Tear down loops

Status: done
Blocked by: 01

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

- [x] Both loops follow the spec's shape and use the glossary's terms;
      neither names the maintainer's worktree tooling.
- [x] The README quickstart links to the doc; nothing it dropped is lost.
- [x] The drift guard (01) passes.

## Comments

2026-12-21 — Done. `docs/workflow.md` explains the loop fields once, then
has Bring up (the Hub with its how-it-works notes, the `make test` details,
the `make -n` caveat, and a variants table for kind-olm, the Workload
Cluster and vind) and Tear down (all four teardowns). The README's Usage
section is a five-line quickstart and a link; its Baseline, workspace,
port, vind and `make -n` paragraphs moved into Bring up, and the deploy-key
note stayed. The drift guard and the unit tests pass, and the doc's links resolve.
