# The path to production

How a change gets from your checkout to a production cluster, and what is
still a stand-in. The mechanics of promotion are in
[`kargo-promotion.md`](./kargo-promotion.md); why it works this way is
[ADR 0002](./adr/0002-one-branch-one-pipeline.md).

## What "production" means here

There is no real production cluster. The **Workload Cluster**
(`argocd-conductr-workload`, Env `envs/workload`), a second kind cluster on
the same host, stands in for one: it is the Stage `cluster-prod`, the end
of the one pipeline. The Hub is the Stage before it, `cluster-test`.

## How a change gets there

1. **Commit on `main`**, the only long-lived branch.
2. **`make gitea-push`** runs the Sync Rehearsal, then pushes to the Hub's
   in-cluster Gitea. The Hub reads `main` and syncs within seconds.
3. **The Hub verifies it.** The commit becomes Freight, Kargo promotes it
   into `cluster-test` automatically and verifies it once the Hub's root
   app synced exactly that commit. `make test` checks the Baseline.
4. **A promotion moves the Gate.** Promoting the Freight to `cluster-prod`
   (a manual decision) moves the branch `stage/cluster-prod` to that
   commit. Nothing is copied: the Gate is always an older `main`.
5. **The production cluster pulls it.** Its own Argo CD reads only the
   Gate, its Argo CD, Argo Rollouts, Kargo shard and `orders` included.

The **Release**, `git push origin main`, is a separate step. On kind the
Hub and the Workload Cluster read the Hub's Gitea, so a promotion does not
wait for it: GitHub gets what the Hub ran, and a fresh clone boots from it.
With a Hub that reads GitHub, the Release would come before step 3.

```sh
make kargo-setup          # the Kargo project, once per Hub
make kargo-cluster-demo   # a push, its promotion, and a rollback
```

The demo, played at 2× (84 seconds in real time, on two clusters that were
already up; the output is cut to the demo's own log):

![A promotion from the Hub to the Workload Cluster, and its rollback](../assets/promotion.gif)

## How a production cluster comes up and joins

```sh
make cluster-workload-up  # kind + Cilium + Argo CD + root app
make kargo-connect        # wires its Kargo shard to the Hub
```

- **Its Env.** OpenTofu creates the root app from
  `envs/app-root.tmpl.yaml`, pointing at `envs/workload` on the revision
  `gitops_revision` names in `tf/workload.tfvars`: the Gate. From there the
  cluster manages itself. The root app does not manage itself, so no
  rollback can prune it.
- **Its Kargo shard** connects back to the Hub's Kargo control plane and
  runs only the `cluster-prod` Stage. It promotes and verifies against the
  local Argo CD, so the Hub never reaches into the Workload Cluster; the
  only cross-cluster credential points from the shard to the Hub.
- **Its git server.** By default it reads the Hub's Gitea, like the Hub
  (`GIT_SERVER` works as for `make cluster-up`). With
  `GIT_SERVER=github` it reads GitHub, and refuses to start while the Gate
  is missing there.

## What changes beyond kind

A real production cluster would differ in these ways:

- **A long-lived Hub that reads GitHub.** Gitea is the disposable Change
  loop: its repos live on the Hub, and a Hub rebuild resets promotion
  state. A production Gate belongs on a git server that outlives the Hub
  (ADR 0002, Direction).
- **Its own sealed-secrets key**, brought by the cluster. The Hub makes
  its own key and credentials in the cluster; the Workload Cluster runs no
  Sealed Secrets at all yet.
- **A real load balancer and DNS.** The Hub's LoadBalancer IPs come from
  `cloud-provider-kind` on the host, and the shard reaches the Hub's API
  server by its container name on the `kind` network.
- **Pinned artifacts.** Chart versions are pinned in the Env manifests,
  and the Gate pins the commit. Images are pinned by tag, not digest.
- **No throwaway credentials.** Gitea's admin login is the chart default,
  and the shard's kubeconfig holds a long-lived token for the Hub's
  `kargo-controller` ServiceAccount.
- **Observability on the cluster.** The Workload Cluster runs no
  monitoring, so nothing there can fail a check or fire an alert.

## What isn't done yet

- Kargo is a Trial; whether it becomes a Core Component is open
  ([`promotion-gitops` 01](./plans/promotion-gitops/issues/01-kargo.md)).
- Alerts do not leave the cluster: Alertmanager routes to a `null`
  receiver
  ([`observability` 03](./plans/observability/issues/03-notifications-slack-matrix.md)).
- GitHub still has branches the old pipelines wrote, `stage/cluster-prod`
  among them, without `envs/`, so a Workload Cluster on GitHub would not
  find its Env until they are replaced
  ([`promotion-gitops` 18](./plans/promotion-gitops/issues/18-github-machine-branches.md)).
