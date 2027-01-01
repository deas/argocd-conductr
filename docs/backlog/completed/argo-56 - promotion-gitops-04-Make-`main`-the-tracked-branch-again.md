---
id: ARGO-56
title: 'promotion-gitops 04: Make `main` the tracked branch again'
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.632Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 56000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The whole Hub tracks `wip`, which is ~40 commits ahead of `main` after the
2026-12-20 settling session. Merge `wip` into `main`, then flip every tracked
revision (`make set-gitops-rev REV=main` — mind its `rendered` bug,
`tooling-dx` 05), Kargo Warehouse subscriptions, `envs/workload`, tf and docs.

Decide first: `tf/argocd-conductr-spoke-config` (a kubeconfig with dead certs)
sits in pushed history (c6b5ce0) — rewrite history or accept it.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-21 — Tickets 09 (guard) and 10 (bootstrap picks the branch) make
the flip a one-time change rather than one redone on every merge; do 10 first if possible.

2026-12-21 — `main` is `ee47291`, a squash of `wip` at `d0284c3`, with
the tracked branch switched to `main` (pushed). It was validated from `main`:
static checks; Hub rebuilt and Baseline met; Change, Switch and Promote loops;
workload cluster with `kargo-cluster-demo`; kind-olm on its own Gitea; vind.
The squash leaves `c6b5ce0` out of `main`'s history. Gaps found:
git-server 05, tooling-dx 09, promotion-gitops 11. Ticket 12 scripts the
round. Work continues on `wip`, so the Hub goes back to `wip`.

2026-12-23 — ADR 0002 replaces the flip: git names `main` on every branch,
and `wip` joins `main` through one merge commit, then goes. Ticket 14
carries it out; set this one `done` with it. The "decide first" is decided
by the human: the dead kubeconfig in `c6b5ce0` stays in history, no rewrite.

2026-12-24: done with Ticket 14: `main` is the only long-lived branch, on
GitHub too.

---
<!-- COMMENTS:END -->
