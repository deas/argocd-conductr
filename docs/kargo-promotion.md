# Kargo promotion

How stage propagation works: one pipeline, defined in
`assets/kargo/manifest-kargo.yaml` (project `kargo-default`). Why it works
this way: [ADR 0002](./adr/0002-one-branch-one-pipeline.md), which
supersedes [ADR 0001](./adr/0001-stage-propagation.md). Kargo is a Trial.

## One pipeline, two clusters

Every commit of `main` becomes Freight of the one Warehouse, `cluster` (no
path filter). It moves through two Stages, which are clusters on the same
host:

- **`cluster-test` is the Hub** (`argocd-conductr-helm`). It has no Gate:
  every Hub app reads `main`. Promoting into it writes nothing to git; it
  syncs the Hub's root app and verifies the Freight only once that app
  synced exactly the Freight's commit (`argocd-update` with
  `desiredRevision`, `promotion-gitops` 15). New Freight is promoted into
  it automatically.
- **`cluster-prod` is the Workload Cluster** (`argocd-conductr-workload`;
  Cluster API vocabulary: it has no cluster-management control plane of its
  own). Everything it runs reads its **Gate**, `stage/cluster-prod`: its
  root app, Argo CD, Argo Rollouts, the Kargo shard and `orders`. A
  promotion (a manual decision) moves the Gate to the Freight's commit and
  waits until that cluster's `orders` app synced it.

So the Gate is always an older commit of `main`, and nothing reaches the
Workload Cluster that the Hub did not run first, a change to Argo CD
included.

```sh
git log stage/cluster-prod..main   # what the Workload Cluster has not received
```

### A promotion moves the Gate

The task `promote-gate` clones the Freight's commit and pushes it to
`refs/heads/stage/<stage>` with `force`. There is no copy and no new
commit. `force` lets a rollback move the Gate back; the full ref name lets
the push create a missing Gate. A rollback is a promotion of older Freight.

Kargo is only a convenience here: anyone with push rights moves a Gate by
hand, and the Workload Cluster follows on Argo CD's next poll, Kargo running
or not:

```sh
git push <server> <sha>:refs/heads/stage/cluster-prod --force
# on the Hub's Gitea, through a port-forward; fetch first, Gitea's commits
# (its URL rewrites) are not in your checkout:
tools/gitea git fetch "$(tools/gitea url)" main
tools/gitea git push "$(tools/gitea url)" <sha>:refs/heads/stage/cluster-prod --force
```

The Stage then shows Unhealthy (the Gate is no longer its Freight's commit)
until the next promotion.

That is also the way out when a promotion breaks the Kargo shard itself,
which arrives through the Gate like everything else.

### Where the Gate comes from

A missing Gate starts at that git server's own `main`. `make gitea-push`
(`tools/gitops-push`) creates the Gates the Envs read when the Hub's Gitea
lacks them, at the commit it just pushed, and copies nothing from GitHub.
Gitea's `main` is the pushed branch plus a commit that rewrites the repo
URLs under `envs/`; that commit has Gitea's previous `main` as a parent, so
every commit Gitea ever had as `main` stays in its history, and a Gate can
always move back to one. The Freight is that rewrite commit, so
`git log stage/cluster-prod..main` on Gitea shows it next to your commits.
On GitHub nothing creates Gates for you: `make cluster-workload-up
GIT_SERVER=github` refuses while the Gate is missing and prints the push
that creates it.

The Workload Cluster's root app is created by OpenTofu from
`envs/app-root.tmpl.yaml`, with `revision` from `tf/workload.tfvars`
(`stage/cluster-prod`; `main` for every other cluster). It does not manage
itself, so no promotion or rollback can prune it.

### Two multi-cluster models

- `cluster-test` is **local**: the Hub's own Argo CD syncs the Hub.
- `cluster-prod` is **pull**: the Workload Cluster runs its *own* slim Argo
  CD (root app → `envs/workload`) that pulls its Gate, plus a **Kargo
  controller shard** ([sharded topology](https://docs.kargo.io/operator-guide/architecture))
  that connects back to the Hub's Kargo control plane and executes only
  resources with `shard: workload`, the `cluster-prod` Stage. Its
  `argocd-update` step and Stage health checks resolve against the local
  Argo CD, so freight verification works without the Hub ever reaching
  into the Workload Cluster. The only cross-cluster credential points the
  other way (shard → Hub, see below).

("Hub and spoke" is deliberately avoided here: in this repo that pair
historically meant Open Cluster Management roles.) Which stage the cluster
plays is not part of its identity: it comes from `Stage.spec.shard`
matching the shard controller's name, and from the Gate its root app reads.

### Workload cluster lifecycle

```sh
make cluster-workload-up
```

(kind + cilium + Argo CD — no OLM. It selects the `workload` tofu workspace
and runs `make -C tf apply TFVARS=workload.tfvars`, whose two-phase apply
works around the kubectl provider needing a reachable endpoint at plan time. opentofu
bootstraps Argo CD and the root app pointing at `envs/workload` on its Gate; from there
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

On the default git server, the Hub's in-cluster Gitea, the Workload
Cluster reads its Gate from it too: `make cluster-workload-up` takes the
same `GIT_SERVER` as `make cluster-up`, and Gitea's one URL names the Hub's
node (`argocd-conductr-helm-control-plane:30300`), which every container
and pod on the `kind` network resolves. The shard sends Gitea's login over
plain http, as the Hub's Kargo does.

Gitea is the disposable Change loop: its repos live on the Hub, so **a Hub
rebuild resets promotion state**. Gitea starts empty, the next `make
gitea-push` creates the Gate at the new `main`, and the Workload Cluster
then runs that commit. After a Hub rebuild, run `make kargo-setup` and
`make kargo-connect` again.

```sh
make kargo-setup
make kargo-cluster-demo
```

`tools/kargo-cluster-demo.sh` bumps `APP_VERSION` in the orders base and
pushes it, waits for the Freight, its auto-promotion into `cluster-test`
and its verification there, then creates the `cluster-prod` Promotion and
waits until the Workload Cluster's `orders` serves the new version. Then it
rolls back to the Freight `cluster-prod` had before. It shows
`git log stage/cluster-prod..main` on the Hub's git server at each step.

Notes:

- Expect `cluster-test` to show Unhealthy between a push and the promotion
  of its Freight ("does not match the desired revision"), and Freight
  overtaken by a newer push during its promotion to end Errored after the
  step's 5-minute timeout: the Hub never ran it alone (`promotion-gitops`
  15).
- `cluster-prod` Promotions execute on the Workload Cluster's shard
  controller, including their git steps: the shard reads the repo
  credentials from the Project namespace on the Hub and pushes to the
  Hub's git server itself. kubectl-created Promotions work unchanged: the
  Hub's mutating webhook stamps the Stage's shard label onto them.
- kubectl-created Promotions need **time-sortable names**: the stage
  controller assumes names sort chronologically (Kargo generates
  `<stage>.<ulid>.<freight-prefix>`) and silently ignores any Promotion whose
  name sorts before `status.lastPromotion`. With `generateName`'s random
  suffix the Stage may never record the result (stale `CURRENT FREIGHT`,
  health pinned to an old revision). The demo script mints ULID names, and
  waits on the name the create returns: Kargo 1.12.10's webhook was seen
  giving a kubectl-created Promotion a fresh name.
- `make kargo-setup` applies the project but never deletes: an object
  removed from `assets/kargo/manifest-kargo.yaml` stays on a running Hub
  until deleted by hand. A rebuilt Hub never has it.
