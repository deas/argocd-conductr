# 17 — One pipeline: the Hub has no Gate, the Workload Cluster reads only its Gate

Status: claimed @claude
Blocked by: 15, 16

Main checkout only to prove (the Hub and the Workload Cluster).

**Why:** ADR 0002, decisions 4, 5, 6 and 8. Today the Hub is a Stage in
name only (one app, `reflector`, reads `stage/cluster-test`), the Workload
Cluster's control plane follows the Tracked Branch unpromoted, and a
promotion copies `apps/` into a branch with its own history.

**What:**

- [ ] `assets/kargo/manifest-kargo.yaml` is one Warehouse on `main` with no
      path filter, one PromotionTask and two Stages. The task clones the
      Freight's commit, pushes it to `stage/<stage>` (with `force`, for a
      rollback) and waits for Argo CD.
- [ ] Stage `cluster-test` (the Hub) takes Freight from the Warehouse and
      writes nothing to git. It checks the Hub's apps the way Ticket 15
      chose. `reflector` reads `main` again in `kind-helm` and `kind-olm`;
      nothing names `stage/cluster-test`.
- [ ] Every file in `envs/workload` reads `stage/cluster-prod`, Argo CD and
      the Kargo shard included. The root app OpenTofu writes takes its
      revision from a variable: `envs/app-root.tmpl.yaml` gets `revision`,
      set per var-file (`main` by default, `stage/cluster-prod` in
      `tf/workload.tfvars`).
- [ ] A missing Gate starts at that Git Server's `main`: `tools/gitops-push`
      creates the Gates the Envs name when they are missing and fetches
      nothing from `origin`. On GitHub, `make cluster-workload-up` refuses
      when the Gate is missing and prints the push that creates it.
- [ ] The guard (`test/tracked_branch*.go`): `envs/workload` names only its
      Gate, every other Env only `main`.
- [ ] `tools/kargo-cluster-demo.sh` promotes to the Workload Cluster, then
      rolls back to the Freight before, and shows
      `git log stage/cluster-prod..main` at each step.
- [ ] Docs in the same commits: `docs/kargo-promotion.md` describes the one
      pipeline and the hand move of a Gate
      (`git push <server> <sha>:stage/cluster-prod`); README (How it works,
      Decisions, "Choosing the Hub's git server": a rebuild resets
      promotion state), AGENTS.md (App-of-Apps chain, promotion),
      `.github/copilot-instructions.md`, `docs/workflow.md` (Promote loop).
- [ ] Static checks: the Sync Rehearsal of every Env, `make policy-check`,
      `make lint`, the unit tests.
- [ ] Proven in the Main checkout, and recorded in Ticket 01 as the
      graduation test of ADR 0002 decision 9:
  - a commit pushed with `make gitea-push` becomes Freight, is verified on
    the Hub and promoted to the Workload Cluster; `stage/cluster-prod` is
    that commit;
  - a change to `apps/infra/argo-cd` values reaches the Workload Cluster
    only with the promotion;
  - a rollback moves the Gate back and the Workload Cluster follows;
  - with the shard stopped, a hand push of the Gate reaches the Workload
    Cluster;
  - after `make cluster-down` and `make cluster-up` for the Hub,
    `make kargo-setup` and a promotion work again without hand repair, and
    `make test` passes.

GitHub's `stage/*` branches are handled in Ticket 18.

## Comments

2026-12-23: Written from the grilling session that led to ADR 0002.

2026-12-23: Ticket 15 proved the steps on Kargo 1.12.10. The push step
needs `force: true` and `targetBranch: refs/heads/stage/${{ ctx.stage }}`
(a plain `stage/<stage>` fails when the Gate is missing, because the
checkout is a detached HEAD). The Hub's Stage checks with `argocd-update`
and `desiredRevision` set to the Freight's commit; without it Kargo
verifies Freight the Hub never ran. Expect the Hub's Stage to show
Unhealthy between a push and the promotion of its Freight, and overtaken
Freight to end Errored after 5 minutes.
