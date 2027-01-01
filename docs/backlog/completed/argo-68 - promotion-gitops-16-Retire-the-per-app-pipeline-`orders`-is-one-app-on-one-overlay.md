---
id: ARGO-68
title: >-
  promotion-gitops 16: Retire the per-app pipeline: `orders` is one app on one
  overlay
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.177Z'
labels: []
milestone: m-10
dependencies:
  - ARGO-66
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 68000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7, 8, 9]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Main checkout only to prove (the Hub and the Workload Cluster).

**Why:** ADR 0002, decisions 3 and 7. `orders` reaches the Hub through
Rendered Configs (`stages/test`, `stages/prod`, two namespaces) and the
Workload Cluster through `envs/kind`, an overlay no Hub app runs. One
overlay on both makes what the Hub verified the thing that is promoted.

**What:**

GitHub's `rendered` branch is deleted in Ticket 18.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `apps/apps/orders/envs/kind` carries the canary Rollout that `stages/test` has today, in namespace `orders`. `apps/apps/orders/stages/` is gone, with its `STAGE` variable and the 2 prod replicas.
- [x] #2 The Hub's Envs (`kind-helm`, `kind-olm`, `vind-helm`) run one `orders` app from that overlay on `main`. `appset-rendered-apps.yaml` is gone from all three. No Argo CD resource moves under `apps/`.
- [x] #3 `envs/workload` runs Argo Rollouts, at the chart version the Hub pins, so the shared overlay syncs there. It lands before a promotion brings the Rollout.
- [x] #4 Nothing names `orders-test` or `orders-prod`: the Kyverno policies (`apps/infra/kyverno-policies/base`), the Tetragon policies (`apps/infra/tetragon-policies`), `test/rehearsal_verdict_test.go`, and whatever else `git grep -nE 'orders-(test|prod)'` finds.
- [x] #5 `assets/kargo/manifest-kargo.yaml` loses the `orders` Warehouse, the PromotionTask `promo-process`, the Stages `test` and `prod` and the auto-promotion entry for `test`.
- [x] #6 `tools/kargo-promo-demo.sh` and `make kargo-demo` are gone; the note on Promotion names that `tools/kargo-cluster-demo.sh` points at moves into that script. `tools/gitops-push` no longer seeds `rendered`.
- [x] #7 Docs in the same commits: README (Features, Trials, Decisions), AGENTS.md, `.github/copilot-instructions.md`, `docs/workflow.md`, `docs/kargo-promotion.md` (the per-app section goes), the Velero and Tetragon READMEs.
- [x] #8 Static checks: the Sync Rehearsal of every Env, `make policy-check`, `make lint`, the unit tests.
- [x] #9 Proven in the Main checkout: `make test` passes on the Hub with `orders` a canary Rollout in namespace `orders`, and no `orders-test` or `orders-prod` app or namespace. On the Workload Cluster, Argo Rollouts is Healthy and a promotion (`make kargo-cluster-demo`) brings the Rollout.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-23: Written from the grilling session that led to ADR 0002.

2026-12-24 (agent): Done. Built in `22a2134` on `main`, proven on the Hub
and the Workload Cluster.

- `orders` is one overlay: the Rollout and the zero-replica Deployment moved
  from `stages/test` into `envs/kind`, which now sets namespace `orders`.
  `stages/` is gone, with `STAGE` and the prod replicas. The unused patch
  files in `envs/kind` (`deployment.yml`, `replicas.yml`, `settings.yml`,
  `version.yml`) were already unreferenced and stay.
- The Hub's Envs have `app-orders.yaml`, a plain Application on `main`, in
  place of `appset-rendered-apps.yaml`; `tools/render-env.sh` lost its
  Rendered Config step, since plain Applications render already.
- `envs/workload/app-argo-rollouts.yaml`: chart 2.44.1, the Hub's values
  files, tracking `main` like the rest of that control plane.
- Kyverno matches namespace `orders`. Tetragon keeps one copy, `…-orders`,
  with `orders-test`'s behaviour (a shell is killed); its alert matches
  `.+-orders`, and the promtool test follows.
- The Velero README named neither `orders` nor `rendered`: no change.
- Static checks pass: unit tests, `lint`, `fmt`, `gator-verify`,
  `policy-check`, `test-prom-rules`, the Sync Rehearsal of kind-helm,
  kind-olm, vind-helm and workload (the workload render carries the Rollout
  and Argo Rollouts' CRDs).
- On the Hub: `make gitea-push`; the root pruned `rendered-apps`, with it
  `orders-test`, `orders-prod` and their namespaces. `orders` is Synced and
  Healthy, `simple-rollout` 4/4 in namespace `orders`, Kyverno made
  `orders-quota` and `default-deny-ingress` there, the three Tetragon
  policies are `…-orders`. `kargo-setup` applies but never deletes, so the
  Stages `test` and `prod`, the Warehouse `orders` and the PromotionTask
  `promo-process` were deleted by hand; a rebuilt Hub never has them.
  `make test` passes, only `Watchdog` fires.
- On the Workload Cluster: `make cluster-workload-up` (Gitea), then
  `make kargo-connect`. `argo-rollouts` came up Synced and Healthy from
  `main` before any promotion; `orders` synced the old `stage/cluster-prod`
  (no Rollout yet). `make kargo-cluster-demo` pushed APP_VERSION 13
  (`f44b188`), Freight verified in `cluster-test`, promoted to
  `cluster-prod`; the promotion brought `simple-rollout`, Healthy with 4/4
  pods in `orders`, and the demo saw APP_VERSION 13 there. `make test` on
  the Hub passes afterwards.

---
<!-- COMMENTS:END -->
