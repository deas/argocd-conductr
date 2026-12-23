# 15 — Prove the Kargo steps the single pipeline needs

Status: claimed @claude
Blocked by: none

Main checkout only: it needs the Hub with `make kargo-setup` applied. It
runs on today's Hub, before Ticket 14.

**Why:** ADR 0002 decisions 4 and 6 rest on behaviour read from Kargo's
step reference, not yet run on the pinned chart (1.12.10). Ticket 17 is
built on the answers.

**What:** answer these on the Hub, with a scratch Kargo Project, a scratch
branch on the Hub's Gitea and a throwaway Application, all removed
afterwards (the way `tools/gitea-sync-demo.sh` works: nothing durable is
changed by hand).

- [ ] `git-push` has `force` on the pinned chart.
- [ ] `git-clone` with `checkout.commit`, then `git-push` with
      `targetBranch`: the branch ends at exactly that commit (same SHA, no
      new commit), also when the branch does not exist yet.
- [ ] The same for an older commit with `force: true` (a rollback).
- [ ] `argocd-update` with `desiredRevision` set to the Freight's commit, on
      an app whose `targetRevision` is a branch: the result when the branch
      head is that commit, and when the head has moved past it.
- [ ] The same with `desiredRevision` unset.
- [ ] The Stage's health after the promotion, once the branch moves on: does
      the Stage turn Unhealthy until the next Freight arrives (the symptom
      of Ticket 05)?
- [ ] `## Answer` gives each result with the evidence, and says which check
      the Hub's Stage should use: the revision match, "Synced and Healthy",
      or the Baseline check run in the cluster.
- [ ] ADR 0002's "To prove on the Hub" section is replaced by the outcome.
      If `git-push` cannot move a branch to a commit, the ADR's decision 6
      is amended to the copy and Ticket 17 says so.

## Comments

2026-12-23: Written from the grilling session that led to ADR 0002.
