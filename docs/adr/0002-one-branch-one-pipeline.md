# 0002 — One branch, one pipeline: clusters read `main` or an older `main`

Status: accepted (2026-12-23). Supersedes
[0001](./0001-stage-propagation.md). Partly built: `main` is the only
long-lived branch (`promotion-gitops` 14), and the per-app pipeline is gone
(16). Tickets 17 and 18 carry out the rest; until they land, the
whole-env pipeline is what 0001 describes.

## Context: why 0001 was not simple enough

ADR 0001 split Env from Stage and gave promotion to Kargo. Three layers were
left on top of each other, each solving part of the same problem:

- **The branch name was content.** About 25 `revision:`/`targetRevision:`
  lines under `envs/` and two Kargo Warehouses named `wip`. Bringing a
  change to `main` meant squashing and renaming those lines in one commit,
  so the repo grew `make set-gitops-rev`, `tools/squash-to-main`, a guard
  test (Ticket 09), two standing rules (never commit to `main`, never merge
  `main` into `wip`) and an undecided Ticket for templating the name (10).
  Meanwhile the Hub's in-cluster Gitea had become the default Git Server,
  and `make gitea-push` pushes whatever branch is checked out *as* the
  Tracked Branch. The name in git was only a label.
- **Two pipelines that did not form one path.** `orders` reached the Hub
  through the per-app pipeline (Rendered Configs on `rendered`, the overlays
  `stages/test` and `stages/prod`, two namespaces on the Hub), and the
  Workload Cluster through the whole-env pipeline (a copy of `apps/` on
  `stage/cluster-prod`, the overlay `envs/kind`, which no Hub app ran). What
  `cluster-prod` received had never run upstream.
- **A Hub that was a Stage in name only.** Everything on it read the Tracked
  Branch, except `reflector`, which read `stage/cluster-test` so that Kargo
  had an app to wait on. "Verified in `cluster-test`" meant "`reflector`
  synced a copy of `apps/`". The control plane of every cluster followed the
  Tracked Branch unpromoted, so an Argo CD upgrade reached the Workload
  Cluster with the push, at the same moment as the Hub.

The scenario has not changed: one team manages every cluster from this repo.

## Decision

1. **Git names `main` everywhere.** No file names a working branch.
   Unreleased work reaches a cluster only through the Hub's Gitea
   (`make gitea-push`), which receives the checked-out branch as `main`.
2. **`main` is the only long-lived branch.** Work happens on `main` or on
   short-lived branches (worktrees included) cut from it. The **Release** is
   `git push origin main`, an ordinary fast-forward, after `make test`
   passed on the Hub. There is no squash and no second human branch.
3. **Kargo promotes, in one pipeline, whole clusters.** The per-app
   pipeline, the `rendered` branch and Rendered Configs retire.
4. **The Hub is the first Stage and has no Gate.** It always reads `main`.
   Its Stage takes Freight straight from the Warehouse; a promotion into it
   writes nothing to git and only checks that the Hub's apps are Synced and
   Healthy at the Freight's commit.
5. **Every other cluster reads only its Gate**, `stage/<stage>`, control
   plane included (root app, `envs/<env>`, Argo CD, the Kargo shard). This
   reverses 0001's decision 5: a control-plane change now reaches the Hub
   first, where the Baseline catches it.
6. **A promotion moves the Gate to the Freight's commit.** A Gate is always
   a commit of `main`, an older one. Nothing is rendered or copied, so
   `git log stage/cluster-prod..main` is what a cluster has not received,
   and `git push <server> <sha>:stage/cluster-prod` does by hand what Kargo
   does.
7. **Clusters differ by Env and Cluster Class only.** No folder is named
   after a Stage (`apps/apps/<app>/stages/` goes). The Hub and the Workload
   Cluster run the same `orders` overlay in the same namespace. A cluster
   that needs other sizing gets its own Cluster Class, named after the kind
   of cluster.
8. **A missing Gate starts at that Git Server's `main`.** Nothing is seeded
   from one Git Server to another. A Hub rebuild on Gitea resets promotion
   state: the Gates and Kargo's record start again.
9. **Kargo stays a Trial**, applied by `make kargo-setup`. The Baseline does
   not depend on it: the Hub reads `main`, and a Gate can be moved by hand.
   It may graduate to Core Component after one promotion to the Workload
   Cluster, one rollback and one Hub rebuild have passed without hand
   repair.

Kept from 0001: an Env is not a Stage (its decision 1), Kargo moves changes
between Stages (2), humans edit one branch (3), and promotion output is
machine-owned (4, now a ref and no longer a commit of its own).

## Consequences

- `make set-gitops-rev`, `tools/squash-to-main`, the "Release to main" loop
  and both of its rules go. The guard of Ticket 09 becomes: `envs/` names
  only `main`, and the Workload Cluster's Env only its Gate. Ticket 10
  (templating the branch) has nothing left to solve; its one remnant, the
  revision of the root app OpenTofu writes, is a variable per var-file.
- `make cluster-up GIT_SERVER=github` from an unreleased checkout deploys
  GitHub's `main`, not the checkout. GitHub means released, Gitea means in
  work. A cold `make cluster-up` boots from GitHub's `main` until it
  switches to Gitea.
- Pushing `main` before `make test` passed can break the cold boot of a
  fresh clone. That check before the push is the one rule left.
- The gate verifies what the Hub runs. A change to the Workload Cluster's
  own Env files (`envs/workload`) is delayed by the gate but not verified
  by it, because the Hub runs `envs/kind-helm`. Keep such files small.
- The Workload Cluster's Gate must exist before `make cluster-workload-up`,
  since the cluster boots from it (decision 8 creates it).
- After a Hub rebuild on Gitea the Workload Cluster runs unverified `main`
  until the first promotion. A promotion record that must survive the Hub
  needs GitHub as the Git Server.
- A rollback promotes older Freight, which is not a fast-forward: the push
  step needs `force`.
- If a promotion breaks the Kargo shard, a human moves the Gate to a good
  commit and the cluster's Argo CD pulls it. If it breaks that Argo CD,
  recovery is out of band, as it was under 0001.
- The Workload Cluster runs Argo Rollouts, because the shared `orders`
  overlay carries the canary. The Kyverno and Tetragon policies name the
  `orders` namespace instead of `orders-test` and `orders-prod`.
- `main`'s history is granular. `wip` joins it through one merge commit, so
  the commits ADR 0001 and the Tickets cite resolve from `main`. The dead
  kubeconfig in `c6b5ce0` stays in history, accepted (`promotion-gitops`
  04).
- Adding a cluster to an existing Stage: bring it up on that Stage's Gate.
  Adding a Stage: a Kargo `Stage` and its Gate. Two Stages that share one
  Env would need the Gate's name out of the Env files; that is not built.

## Proven on the Hub (`promotion-gitops` 15)

Run 2026-12-23 on the pinned chart (1.12.10); the evidence is in Ticket 15.

- Decision 6 holds without copying: `git-clone` with the Freight's commit,
  then `git-push` with `force: true`, moves a Gate to exactly that commit,
  forward and back, with no commit of its own. Two settings are needed:
  `force: true` for a rollback (without it the push fails as
  non-fast-forward and the Gate stays put), and `targetBranch:
  refs/heads/stage/<stage>` to create a missing Gate (the checkout is a
  detached HEAD, so git cannot guess the ref for a new branch).
- The Hub's Stage checks the revision: `argocd-update` with
  `desiredRevision` set to the Freight's commit. Without it, Kargo marked
  Freight verified that the app never ran (the head had moved on), which
  would let a later Stage receive an unverified commit. The cost: the
  Stage shows Unhealthy from a push until the new Freight is promoted, and
  a Freight overtaken during its promotion ends Errored after the step's
  5-minute timeout.

## Direction

Open, for a human to decide:

- Whether Kargo graduates to Core Component once decision 9's test passed
  (`promotion-gitops` 01). Its pipeline would then be deployed by Argo CD.
- Whether the Warehouse leaves out `docs/`, so that a docs-only commit is no
  Freight. With the revision check above, a docs-only push would leave the
  Hub's Stage Unhealthy until the next Freight.
- Whether the Hub's Stage verifies with the Baseline check run in the
  cluster instead of "Synced and Healthy".
- A long-lived Hub that reads GitHub, which is what a real production
  cluster's Gate would need (`promotion-gitops` 13 explains the path).
- PR-time diff of what a Stage would receive (`promotion-gitops` 02).
