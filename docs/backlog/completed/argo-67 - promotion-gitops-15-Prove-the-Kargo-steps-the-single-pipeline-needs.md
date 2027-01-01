---
id: ARGO-67
title: 'promotion-gitops 15: Prove the Kargo steps the single pipeline needs'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.049Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 67000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:17Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7, 8]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Main checkout only: it needs the Hub with `make kargo-setup` applied. It
runs on today's Hub, before Ticket 14.

**Why:** ADR 0002 decisions 4 and 6 rest on behaviour read from Kargo's
step reference, not yet run on the pinned chart (1.12.10). Ticket 17 is
built on the answers.

**What:** answer these on the Hub, with a scratch Kargo Project, a scratch
branch on the Hub's Gitea and a throwaway Application, all removed
afterwards (the way `tools/gitea-sync-demo.sh` works: nothing durable is
changed by hand).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `git-push` has `force` on the pinned chart.
- [x] #2 `git-clone` with `checkout.commit`, then `git-push` with `targetBranch`: the branch ends at exactly that commit (same SHA, no new commit), also when the branch does not exist yet.
- [x] #3 The same for an older commit with `force: true` (a rollback).
- [x] #4 `argocd-update` with `desiredRevision` set to the Freight's commit, on an app whose `targetRevision` is a branch: the result when the branch head is that commit, and when the head has moved past it.
- [x] #5 The same with `desiredRevision` unset.
- [x] #6 The Stage's health after the promotion, once the branch moves on: does the Stage turn Unhealthy until the next Freight arrives (the symptom of Ticket 05)?
- [x] #7 `## Answer` gives each result with the evidence, and says which check the Hub's Stage should use: the revision match, "Synced and Healthy", or the Baseline check run in the cluster.
- [x] #8 ADR 0002's "To prove on the Hub" section is replaced by the outcome. If `git-push` cannot move a branch to a commit, the ADR's decision 6 is amended to the copy and Ticket 17 says so.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:17Z

---

### Answer

Run 2026-12-23 on the Hub (Kargo v1.12.10, chart 1.12.10) with a scratch
Gitea repo `kargo-lab`, a scratch Kargo Project `kargo-lab` (one Warehouse
on `main`, four Stages) and four throwaway Applications, all deleted
afterwards; `make test` passed before and after. Commits `c1`..`c4` were
pushed to the scratch `main` one after another, each with its own Freight.
Source read alongside: `pkg/controller/git/work_tree.go` (`Push`),
`pkg/promotion/runner/builtin/git_pusher.go`, `argocd_updater.go`,
`pkg/health/checker/builtin/argocd.go`, all at tag `v1.12.10`.

**`git-push` has `force`.** Yes (`git-push-config.json`). With `force` the
step skips integrating the remote branch (its default policy is
`RebaseOrMerge`) and runs `git push origin HEAD:<targetBranch> --force`.

**`git-clone` with `checkout.commit`, then `git-push` with `targetBranch`:**

| Gate before | Freight | `force` | Result |
| --- | --- | --- | --- |
| missing | `c1` | either, `targetBranch: stage/gate` | **Errored**: the checkout is a detached HEAD, git cannot guess `refs/heads/` for a new branch ("The destination you provided is not a full refname") |
| missing | `c1` | either, `targetBranch: refs/heads/stage/gate` | Succeeded, Gate = `c1` exactly |
| `c1` | `c2` | no | Succeeded, Gate = `c2` exactly (fast-forward, no new commit) |
| `c2` | `c1` | no | **Errored**: `non-fast-forward`, Gate stays `c2` (fails loudly, not silently) |
| `c1` | `c3` | yes | Succeeded, Gate = `c3` |
| `c3` | `c1` | yes | Succeeded, Gate = `c1` (the rollback) |
| `c1` | `c3` | yes, `targetBranch: stage/gate-force` | Succeeded: the plain name works once the branch exists |

In every success the Gate's Application synced exactly the Freight's commit.
So decision 6 holds without the copy fallback, with two rules for Ticket 17:
`force: true` (a rollback needs it) and `targetBranch:
refs/heads/stage/${{ ctx.stage }}` (a missing Gate needs it, whoever
creates Gates).

**`argocd-update` on an app whose `targetRevision` is `main`.** The sync
Kargo starts names no revision, so Argo CD always syncs the branch head.

| `desiredRevision` | Head when promoting | Promotion | Stage afterwards |
| --- | --- | --- | --- |
| Freight's commit | = Freight (`c3`) | Succeeded, Freight verified | Healthy |
| Freight's commit | moved past (`c2`, head `c4`) | **Errored** after the step's 5m timeout | (stays on the old Freight) |
| unset | = Freight (`c3`) | Succeeded, Freight verified | Healthy |
| unset | moved past (`c2`, head `c4`) | Succeeded, **`c2` marked verified** while the app runs `c4` | Healthy |

**Stage health once the branch moves on.** With `desiredRevision` set,
pushing `c4` turned the Stage on `c3` **Unhealthy** ("does not match the
desired revision") while its app was Synced/Healthy at `c4`: the symptom
of Ticket 05, inherent to the revision match. Unset, the Stage stayed
Healthy.

**Which check the Hub's Stage should use: the revision match**
(`desiredRevision` = the Freight's commit). "Synced and Healthy" alone
verifies Freight the Hub never ran (`c2` above), so a later Stage would
receive a commit the Hub did not verify, which breaks ADR 0002's point.
The revision match only verifies what the Hub synced. Its costs, for
Ticket 17 to accept or soften:

- Between a push and the promotion of the new Freight the Stage shows
  Unhealthy. Auto-promotion of every Freight (Warehouse without a path
  filter, as Ticket 17 has it) keeps that window short; a path filter on
  `docs/` would keep the Stage Unhealthy after a docs-only push.
- Freight overtaken by a newer push during its promotion ends Errored
  after 5 minutes. That is the correct verdict (the Hub never ran it
  alone); a shorter step timeout would make it quicker, not tested here.

The Baseline check run in the cluster would check more (alerts too) but
has the same revision question; it stays the human's open decision
(ADR 0002, Direction).

---

author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-23: Written from the grilling session that led to ADR 0002.

---
<!-- COMMENTS:END -->
