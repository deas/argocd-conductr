# 0001 — Stage propagation: Kargo promotes, folders no longer map stages

Status: superseded by [0002](./0002-one-branch-one-pipeline.md) on
2026-12-23. Accepted 2026-07-11, recorded 2026-12-21. It still describes the
tree until `promotion-gitops` Tickets 14 to 18 land, and stays as the
history of how we got here.

## Context: how we got here

**2024 – mid 2025: folders map stages.** The README's original decision: "a
single long lived branch `main` and map environments with directories",
"single level environment staging with one cluster per environment", no
staging by name or namespace, pull over push. An env folder
(`envs/<env>/`, `apps/*/envs/<env>/`) *was* the stage. In practice no stage pair
ever existed: the envs (`local`, `local-helm`, `localhost`, `spoke`) were
cluster footprints and roles, and a change reached every env the moment it
hit `main` — the README's own caveat: "shared bits kick in on all
environments". There was no promotion step.

**2025-06 (`0ad0179`): first Kargo attempt.** `kargo` was added as yet
another *env* (`envs/kargo`, `apps/apps/orders/envs/kargo`), with rendered
manifests committed to `wip` under `rendered/`. Env names began to mean two
things: a cluster footprint and a pipeline position.

**2026-07-11: the axes split.**
- `1402f13` — a working `orders` pipeline, `test` → `prod`, on Kargo 1.x.
- `05b634e` — stage overlays moved from `apps/apps/orders/envs/{test,prod}`
  to `apps/apps/orders/stages/{test,prod}`; the rendered output moved to the
  machine-owned `rendered` branch, still one folder per stage.
- `a6ad927` — the whole-env pipeline, `cluster-test` → `cluster-prod`,
  between two kind clusters, on machine-owned `stage/cluster-*` branches.
- `c6b5ce0` — envs renamed to cluster class + bootstrap flavor (`local` →
  `kind-olm`/`kind`, `local-helm` → `kind-helm`); `envs/kargo`,
  `envs/localhost` and `envs/spoke` retired. "Stages and roles stay out of
  env names."
- `c33a101` — the workload cluster pulls: its own Argo CD plus a Kargo
  controller shard.

**2026-12-20: gate narrowed.** All Hub infra appsets had read
`stage/cluster-test`, so a fresh Hub without `make kargo-setup` ran
months-old config. `111b311` ungated the Hub (everything tracks `wip`);
`e0b7cec` re-gated one app, `reflector`, so `cluster-test` can verify
Freight again (`promotion-gitops` 06). `53a5e0b` pinned each
`orders-<stage>` app to its own render commit (`promotion-gitops` 05).

## Decision

1. **An Env is not a Stage.** An Env (`envs/<env>`, `apps/*/envs/<class>`)
   names a cluster class plus bootstrap flavor: what a cluster looks like.
   Nothing promotes between envs. Do not add stage-named env folders
   (`envs/prod`, `apps/*/envs/test`).
2. **Kargo moves changes between stages.** A `wip` commit becomes Freight;
   a Stage takes it by Promotion (automatic into the first stage, manual
   and verified-upstream after). Definitions:
   `assets/kargo/manifest-kargo.yaml`; mechanics: `docs/kargo-promotion.md`.
3. **Humans edit one branch.** Stage variance lives in folders on `wip`
   (`apps/apps/<app>/stages/<stage>`), never in human-edited branches.
4. **Promotion output is machine-owned.** Only Kargo writes it, and Argo CD
   reads it:
   - per app: `rendered/apps/<app>/<stage>/` on the `rendered` branch
     (Rendered Configs, flat YAML);
   - whole env: the `apps/` tree copied to `stage/cluster-<stage>`.
5. **The control plane is never promoted.** `envs/**`, root, argo-cd, the
   appsets and the Kargo shard track `wip` on every cluster, so a broken
   promotion cannot disable the machinery that would promote the fix.
6. **While Kargo is a Trial, the Hub's gate stays narrow**: only
   `reflector` reads `stage/cluster-test`, and the Hub must reach its
   Baseline without Kargo.

## Consequences

- Argo CD never reads `stages/<stage>` overlays directly; they are Kargo's
  render input. An app pointed at them on `wip` would bypass promotion.
- The original "one cluster per stage" holds for the whole-env pipeline
  only. The per-app pipeline runs `orders-test` and `orders-prod` as
  namespaces on the Hub — a deliberate exception for a single-host demo.
- `stage/*` branches are deployment state on branches, which the old README
  warned against. They are tolerated because no human edits them; they are
  regenerable by promotion.
- On the Hub's Gitea, a rebuild resets `rendered` and `stage/*` to GitHub's
  copies until the next promotion (`promotion-gitops` 07, accepted).
- Adding a stage: a `stages/<stage>` overlay plus a Kargo `Stage`;
  `rendered-apps` picks up the folder after the first promotion.

## Direction

Decided:
- Flip the tracked branch `wip` → `main` once Kargo is stable: Warehouse
  subscriptions, pinned control-plane refs, `envs/workload`, tf
  (`promotion-gitops` 04).

Open, for a human to decide (not yet Tickets unless linked):
- Whether Kargo graduates from Trial to Core Component
  (`promotion-gitops` 01), and then how far to widen the Hub's gate beyond
  `reflector`.
- Whether more apps than `orders` get stage overlays and Rendered Configs,
  and whether the per-app stages should move to their own clusters to
  restore "one cluster per stage".
- Whether to keep two pipelines, or let the whole-env pipeline subsume the
  per-app one.
- PR-time diff of what each stage would receive (`promotion-gitops` 02).
