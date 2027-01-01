# Promotion & GitOps workflow

No Backlog item yet. This Plan collects the open ideas for one area, as Tickets
a human has not triaged. They came from the "Promotion & GitOps workflow"
section of the old `docs/TODO.md`, which commit `62ac5f1` removed.
Its Tickets are in `docs/backlog/`, under the milestone
`promotion-gitops`, and this spec adds nothing beyond them.

2026-12-23: [ADR 0002](../../adr/0002-one-branch-one-pipeline.md) decides the
shape this Plan builds: one branch, one pipeline. Tickets 14 to 18 carry it
out, in this order:

1. 14, `main` is the only long-lived branch.
2. 15, prove the Kargo steps the single pipeline needs (can run before 14).
3. 16, retire the per-app pipeline.
4. 17, one pipeline: the Hub has no Gate, the Workload Cluster reads only
   its Gate.
5. 18, clean up GitHub's machine-owned branches.
