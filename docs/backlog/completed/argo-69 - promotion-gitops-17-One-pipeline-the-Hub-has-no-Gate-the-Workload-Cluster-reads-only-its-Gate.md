---
id: ARGO-69
title: >-
  promotion-gitops 17: One pipeline: the Hub has no Gate, the Workload Cluster
  reads only its Gate
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.300Z'
labels: []
milestone: m-10
dependencies:
  - ARGO-67
  - ARGO-68
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 69000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7, 8, 9]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Main checkout only to prove (the Hub and the Workload Cluster).

**Why:** ADR 0002, decisions 4, 5, 6 and 8. Today the Hub is a Stage in
name only (one app, `reflector`, reads `stage/cluster-test`), the Workload
Cluster's control plane follows the Tracked Branch unpromoted, and a
promotion copies `apps/` into a branch with its own history.

**What:**

GitHub's `stage/*` branches are handled in Ticket 18.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `assets/kargo/manifest-kargo.yaml` is one Warehouse on `main` with no path filter, one PromotionTask and two Stages. The task clones the Freight's commit, pushes it to `stage/<stage>` (with `force`, for a rollback) and waits for Argo CD.
- [x] #2 Stage `cluster-test` (the Hub) takes Freight from the Warehouse and writes nothing to git. It checks the Hub's apps the way Ticket 15 chose. `reflector` reads `main` again in `kind-helm` and `kind-olm`; nothing names `stage/cluster-test`.
- [x] #3 Every file in `envs/workload` reads `stage/cluster-prod`, Argo CD and the Kargo shard included. The root app OpenTofu writes takes its revision from a variable: `envs/app-root.tmpl.yaml` gets `revision`, set per var-file (`main` by default, `stage/cluster-prod` in `tf/workload.tfvars`).
- [x] #4 A missing Gate starts at that Git Server's `main`: `tools/gitops-push` creates the Gates the Envs name when they are missing and fetches nothing from `origin`. On GitHub, `make cluster-workload-up` refuses when the Gate is missing and prints the push that creates it.
- [x] #5 The guard (`test/tracked_branch*.go`): `envs/workload` names only its Gate, every other Env only `main`.
- [x] #6 `tools/kargo-cluster-demo.sh` promotes to the Workload Cluster, then rolls back to the Freight before, and shows `git log stage/cluster-prod..main` at each step.
- [x] #7 Docs in the same commits: `docs/kargo-promotion.md` describes the one pipeline and the hand move of a Gate (`git push <server> <sha>:stage/cluster-prod`); README (How it works, Decisions, "Choosing the Hub's git server": a rebuild resets promotion state), AGENTS.md (App-of-Apps chain, promotion), `.github/copilot-instructions.md`, `docs/workflow.md` (Promote loop).
- [x] #8 Static checks: the Sync Rehearsal of every Env, `make policy-check`, `make lint`, the unit tests.
- [x] #9 Proven in the Main checkout, and recorded in Ticket 01 as the graduation test of ADR 0002 decision 9: - a commit pushed with `make gitea-push` becomes Freight, is verified on the Hub and promoted to the Workload Cluster; `stage/cluster-prod` is that commit; - a change to `apps/infra/argo-cd` values reaches the Workload Cluster only with the promotion; - a rollback moves the Gate back and the Workload Cluster follows; - with the shard stopped, a hand push of the Gate reaches the Workload Cluster; - after `make cluster-down` and `make cluster-up` for the Hub, `make kargo-setup` and a promotion work again without hand repair, and `make test` passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-23: Written from the grilling session that led to ADR 0002.

2026-12-23: Ticket 15 proved the steps on Kargo 1.12.10. The push step
needs `force: true` and `targetBranch: refs/heads/stage/${{ ctx.stage }}`
(a plain `stage/<stage>` fails when the Gate is missing, because the
checkout is a detached HEAD). The Hub's Stage checks with `argocd-update`
and `desiredRevision` set to the Freight's commit; without it Kargo
verifies Freight the Hub never ran. Expect the Hub's Stage to show
Unhealthy between a push and the promotion of its Freight, and overtaken
Freight to end Errored after 5 minutes.

2026-12-24: Built and proven in the Main checkout (Kargo 1.12.10, Hub on
its Gitea), recorded in Ticket 01 as ADR 0002's graduation test.

What differs from the What above, and why:

- The Hub's Stage checks its `root` app (`desiredRevision` = the Freight's
  commit); the root app's health covers its Applications. The Workload
  Cluster's task checks `orders`, not `root`: that root app comes from
  OpenTofu and does not manage itself, so no promotion or rollback can
  prune it. It follows the Gate on Argo CD's poll.
- `tools/gitops-push` gives Gitea's URL-rewrite commit two parents, Gitea's
  previous `main` and the pushed branch. Before, each push dropped the
  previous rewrite commit from Gitea's `main`, so a rollback failed:
  `git worktree add … fc12f47: invalid reference`. Now a Gate on Gitea is
  always an older `main`, and a push with nothing new changes nothing.
- The Freight is Gitea's rewrite commit (no path filter any more), so the
  demo follows the head of the server's `main`, not the local commit. It
  waits on the Promotion name `kubectl create` returns: Kargo's webhook
  gave a kubectl-created Promotion a fresh name.
- A hand move on Gitea needs a fetch first, because the commits are not in
  the checkout (`tools/gitea git`, new, runs git through a port-forward).
- The Hub apps' `kargo.akuity.io/authorized-stage` annotations moved from
  the appsets to the Hub flavors' root apps. The first Hub promotion after
  the switch Errored ("not authorized") because it ran before the root app
  synced its new annotation; a retry succeeded. A fresh Hub has no such
  race.

Evidence:

- Commit → Freight → Hub → Workload Cluster: `make kargo-cluster-demo`,
  APP_VERSION 16. Freight `7b81bb9` (Gitea `461a557`), auto-promoted and
  verified in `cluster-test`, promoted to `cluster-prod`; the Gate was
  `461a557` (`git log stage/cluster-prod..main` empty), and `orders` on the
  Workload Cluster ran 16.
- Rollback: the same run promoted the Freight before (`481a211`, Gitea
  `78785c4`). The Gate moved back and `orders` ran 15 again.
- Argo CD only with the promotion: a throwaway `promotion-proof` key in
  `apps/infra/argo-cd/envs/kind-helm/values.yaml` (`6c5a434`). Four minutes
  after `make gitea-push` the Hub's `argocd-cm` had it and the Workload
  Cluster's did not (its `argo-cd` app still on the Gate, `78785c4`). It
  arrived 90 s after promoting Freight `7677433`.
- Shard stopped: root and `kargo-shard` auto-sync off, `kargo-controller`
  scaled to 0. The key was reverted (`5392767`), and
  `tools/gitea git push … 5392767:refs/heads/stage/cluster-prod --force`
  after a fetch moved the Gate. 50 s later the key was gone on the
  Workload Cluster. Auto-sync back on, the shard came back 1/1.
- Hub rebuild: `make cluster-down`, `make cluster-up` (rc 0). Its
  `gitea-push` created `stage/cluster-prod` at Gitea's new `main`, nothing
  from GitHub. Then `make kargo-setup`, `make kargo-connect`, `make
  kargo-cluster-demo` (APP_VERSION 17 promoted to the Workload Cluster;
  no Freight before, so no rollback) and `make test`, all passing with
  no hand repair. The Workload Cluster kept running and followed its Gate
  to the rebuilt Hub's Gitea.
- Static checks: the Sync Rehearsal of kind-helm, kind-olm, vind-helm
  and workload, `make policy-check`, `make gator-verify`, `make lint`,
  the unit tests.

---
<!-- COMMENTS:END -->
