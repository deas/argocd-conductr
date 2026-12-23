# Kargo promotion

How stage propagation works today. Why it works this way, how it got here
and where it is heading: [ADR 0001](./adr/0001-stage-propagation.md), and
[ADR 0002](./adr/0002-one-branch-one-pipeline.md), which supersedes it.

This page describes the pipeline that runs today: ADR 0001's whole-env
pipeline, defined in `assets/kargo/manifest-kargo.yaml` (project
`kargo-default`). ADR 0001's per-app pipeline (Rendered Configs on a
`rendered` branch, `orders` in stages `test` and `prod`) is gone
(`promotion-gitops` 16): `orders` is one app on one overlay,
`apps/apps/orders/envs/kind`, on the Hub and the Workload Cluster alike.
ADR 0002 turns what is left into one pipeline of Gates: the Hub is its
first Stage, and a promotion moves a cluster's Gate (`stage/<stage>`) to an
older commit of `main` (`promotion-gitops` 17).

## Whole-env promotion between clusters

The pipeline promotes the **entire workload config** (`apps/**`) between two
kind clusters on the same host: the hub (`argocd-conductr-helm`, stage
`cluster-test`) and a **workload cluster** (`argocd-conductr-workload`,
stage `cluster-prod`) — Cluster API vocabulary: it has no cluster-management
control plane of its own. The two stages use the two multi-cluster models:

- `cluster-test` is **local**: the hub's own Argo CD syncs one app,
  `reflector`, from `stage/cluster-test` — see *Gate narrowed* below.
- `cluster-prod` is **pull**: the workload cluster runs its *own* slim Argo
  CD (root app → `envs/workload`) that pulls `stage/cluster-prod`, plus a
  **Kargo controller shard** ([sharded topology](https://docs.kargo.io/operator-guide/architecture))
  that connects back to the hub's Kargo control plane and executes only
  resources with `shard: workload` — the `cluster-prod` Stage. Its
  `argocd-update` step and Stage health checks resolve against the local
  Argo CD, which is what keeps freight verification working without the hub
  ever reaching into the workload cluster. There is no Argo CD cluster
  secret on the hub anymore; the only cross-cluster credential points the
  other way (shard → hub, see below).

("Hub and spoke" is deliberately avoided here: in this repo that pair
historically meant Open Cluster Management roles.) Which stage the cluster
plays is not part of its identity — it comes from `Stage.spec.shard`
matching the shard controller's name, and from which stage branch
`envs/workload` tracks.

### What is promoted

Any `main` commit touching `apps/**` becomes Freight of the `cluster`
Warehouse. There is no hydration: each stage branch
(`stage/cluster-test`, `stage/cluster-prod`) carries a machine-owned **copy
of the `apps/` tree** at the promoted commit, and Argo CD keeps rendering
helm/kustomize from it exactly as it would from `main`. Promotion is a plain
copy (git-clone → git-clear → copy → commit → push → argocd-update).

### Who reads what

- **Hub infra appsets** (`infra-helm`, `infra-misc`, `infra-helm-local`)
  read `main`, except `reflector`, which reads `stage/cluster-test`
  (*Gate narrowed* below).
- **The Hub's `orders`** (`envs/*/app-orders.yaml`) reads `main`: the
  same overlay as the Workload Cluster's, in namespace `orders`.
- **Workload-cluster apps** (`envs/workload/`, plain Applications — a
  deliberately slim subset: `orders`) are synced by the
  workload cluster's own Argo CD from `stage/cluster-prod`.
- **The control plane is deliberately NOT promoted**: `envs/**` (root apps,
  appsets, `app-argo-cd`, the kargo shard, Argo Rollouts for the `orders`
  canary) and the cilium bootstrap keep
  tracking `main` on *both* clusters. Never gate the machinery that applies
  promotions — in particular the shard controller tracks `main` (values
  inline in `envs/workload/app-kargo-shard.yaml`) so a broken promotion can
  never take down the thing that would promote the fix.

### Gate narrowed

Kargo is still a Trial, and the hub has to come up clean without it
(no PAT, no `make kargo-setup`). So only one small hub app is gated:
`reflector` reads `stage/cluster-test` (kind-helm and kind-olm; vind reads
`main`), every other hub app tracks `main`, and the `cluster-test` stage's
`argocd-update` step waits for `reflector` alone. A broken promotion can
only hurt `reflector`. The branch exists before any promotion: GitHub keeps
it, and a hub on Gitea gets it copied from GitHub on its first push.
Gating more is a decision for when Kargo settles.

### Workload cluster lifecycle

```sh
make cluster-workload-up
```

(kind + cilium + Argo CD — no OLM. It selects the `workload` tofu workspace
and runs `make -C tf apply TFVARS=workload.tfvars`, whose two-phase apply
works around the kubectl provider needing a reachable endpoint at plan time. opentofu
bootstraps Argo CD and the root app pointing at `envs/workload`; from there
the cluster manages itself, including the `argo-cd` app taking over the helm
release and the `kargo-shard` app installing the controller-only kargo
chart.)

Wire the shard to the hub's Kargo control plane:

```sh
make kargo-connect
```

It runs `tools/kargo-shard-kubeconfig.sh` and restarts the shard controller
so it picks the kubeconfig up. The script mints a long-lived token for the hub's `kargo-controller`
ServiceAccount — reusing that SA means the per-Project secret RoleBindings
Kargo maintains (git credentials!) apply to the shard as well — and stores
it as kubeconfig secret `kargo-control-plane-kubeconfig` on the workload
cluster. The server is `https://argocd-conductr-helm-control-plane:6443`:
the container name resolves through docker's embedded DNS inside the kind
network and is in the API server cert SANs, so it is immune to container IP
drift.

### Running it

On the default git server, the hub's in-cluster Gitea, the workload
cluster reads `stage/cluster-prod` from it too: `make cluster-workload-up`
takes the same `GIT_SERVER` as `make cluster-up`, and Gitea's one URL names
the hub's node (`argocd-conductr-helm-control-plane:30300`), which every
container and pod on the `kind` network resolves. The shard sends Gitea's
login over plain http, as the hub's Kargo does.

Gitea is the disposable Change loop: its repos live on the hub, so a hub
rebuild starts it empty and `make gitea-push` copies `stage/*` from
GitHub, which Kargo on Gitea never writes. Promotions
therefore reset to GitHub's copies, and the workload cluster runs what
GitHub's `stage/cluster-prod` holds until the next promotion (`make
kargo-cluster-demo`). After a hub rebuild, run `make kargo-setup` and
`make kargo-connect` again.

```sh
make kargo-cluster-demo
```

`tools/kargo-cluster-demo.sh` bumps `APP_VERSION` in the orders base, waits for `cluster` Freight, auto-promotion
into `cluster-test`, verification (the hub's gated app, `reflector`, healthy
at the new revision), then creates the `cluster-prod`
Promotion and waits until the workload cluster's `orders` deployment serves
the new version.

Notes:

- `cluster-prod` Promotions execute on the workload cluster's shard
  controller, including their git steps — the shard reads the repo
  credentials from the Project namespace on the hub and pushes to the
  hub's git server itself. kubectl-created Promotions work unchanged: the hub's mutating
  webhook stamps the Stage's shard label onto them.
- A no-op promotion (apps/ tree unchanged on the branch) makes `git-commit`
  return `Skipped`.
- kubectl-created Promotions need **time-sortable names**: the stage
  controller assumes names sort chronologically (Kargo generates
  `<stage>.<ulid>.<freight-prefix>`) and silently ignores any Promotion whose
  name sorts before `status.lastPromotion` — with `generateName`'s random
  suffix the Stage may never record the result (stale `CURRENT FREIGHT`,
  health pinned to an old revision). The demo script mints ULID names.
- The source branch is `main`, the only long-lived branch (ADR 0002,
  `promotion-gitops` 14). One pipeline with Gates replaces this one in
  Ticket 17.
