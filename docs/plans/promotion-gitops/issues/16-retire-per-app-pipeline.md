# 16 — Retire the per-app pipeline: `orders` is one app on one overlay

Status: ready-for-agent
Blocked by: 14

Main checkout only to prove (the Hub and the Workload Cluster).

**Why:** ADR 0002, decisions 3 and 7. `orders` reaches the Hub through
Rendered Configs (`stages/test`, `stages/prod`, two namespaces) and the
Workload Cluster through `envs/kind`, an overlay no Hub app runs. One
overlay on both makes what the Hub verified the thing that is promoted.

**What:**

- [ ] `apps/apps/orders/envs/kind` carries the canary Rollout that
      `stages/test` has today, in namespace `orders`.
      `apps/apps/orders/stages/` is gone, with its `STAGE` variable and the
      2 prod replicas.
- [ ] The Hub's Envs (`kind-helm`, `kind-olm`, `vind-helm`) run one `orders`
      app from that overlay on `main`. `appset-rendered-apps.yaml` is gone
      from all three. No Argo CD resource moves under `apps/`.
- [ ] `envs/workload` runs Argo Rollouts, at the chart version the Hub
      pins, so the shared overlay syncs there. It lands before a promotion
      brings the Rollout.
- [ ] Nothing names `orders-test` or `orders-prod`: the Kyverno policies
      (`apps/infra/kyverno-policies/base`), the Tetragon policies
      (`apps/infra/tetragon-policies`), `test/rehearsal_verdict_test.go`,
      and whatever else `git grep -nE 'orders-(test|prod)'` finds.
- [ ] `assets/kargo/manifest-kargo.yaml` loses the `orders` Warehouse, the
      PromotionTask `promo-process`, the Stages `test` and `prod` and the
      auto-promotion entry for `test`.
- [ ] `tools/kargo-promo-demo.sh` and `make kargo-demo` are gone; the note
      on Promotion names that `tools/kargo-cluster-demo.sh` points at moves
      into that script. `tools/gitops-push` no longer seeds `rendered`.
- [ ] Docs in the same commits: README (Features, Trials, Decisions),
      AGENTS.md, `.github/copilot-instructions.md`, `docs/workflow.md`,
      `docs/kargo-promotion.md` (the per-app section goes), the Velero and
      Tetragon READMEs.
- [ ] Static checks: the Sync Rehearsal of every Env, `make policy-check`,
      `make lint`, the unit tests.
- [ ] Proven in the Main checkout: `make test` passes on the Hub with
      `orders` a canary Rollout in namespace `orders`, and no `orders-test`
      or `orders-prod` app or namespace. On the Workload Cluster, Argo
      Rollouts is Healthy and a promotion (`make kargo-cluster-demo`)
      brings the Rollout.

GitHub's `rendered` branch is deleted in Ticket 18.

## Comments

2026-12-23: Written from the grilling session that led to ADR 0002.
