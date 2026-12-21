# Workflow

The root [`Makefile`](../Makefile) is the front door: `make` lists every
target. This doc describes the few **loops** people and agents actually run,
each as a short sequence of targets. Terms follow
[`CONTEXT.md`](../CONTEXT.md): the **Main checkout** owns the running
clusters, the **Tracked branch** is what the Hub follows, the **Git server**
is where a cluster reads the repo from.

Every loop says:

- **Acts on** — which cluster or Git server it changes.
- **Main checkout only** — *yes* when it acts on a cluster or a Git server.
  Any other checkout (a fork's second clone, an extra worktree) has no
  cluster state, and would build a second cluster under the same name.
- **Needs** — what must be in place first.
- **Done when** — the end state you can observe.

## Bring up

**Purpose:** a cluster from nothing — kind node, cilium, Argo CD, root app —
that then manages itself from git.
**Acts on:** a new kind cluster; with the default Git server, also the
Hub's in-cluster Gitea.
**Main checkout only:** yes.
**Needs:** the tools (`make install-tools`), Docker, and the sealed-secrets
key at `secret-sealed-secrets.yaml` in the repo root (gitignored; see the
README, *Secrets*). `make cluster-up` refuses to start without it.

```sh
make cluster-up    # the Hub (helm flavor), reading its in-cluster Gitea
make test          # the Baseline check
```

**Done when:** `make test` passes — every Argo CD Application Synced and
Healthy, and no alert firing except `Watchdog` (the Baseline, `CONTEXT.md`).

How it works:

- `cluster-up` drives the OpenTofu module in [`tf/`](../tf) (kind → cilium →
  Argo CD → root app). It picks the tofu workspace and tfvars per cluster
  and selects that workspace only while it runs (`tools/in-tofu-workspace`),
  so you never run `tofu workspace` yourself. The engine is `make -C tf
  apply`; `make cluster-up` wraps it.
- It publishes the Argo CD server on a host port picked once per checkout
  and workspace (other copies of this repo may share the machine, so none is
  fixed) and prints its URL. If something else holds that port, `make -C tf
  repick-argocd-port` picks another; the next apply recreates the cluster on
  it.
- It starts `make cloud-provider-kind`, the host-side LoadBalancer helper
  all kind clusters here share.
- `GIT_SERVER` picks the Git server: `gitea` (default), `github`, or a repo
  URL. With Gitea, Argo CD still boots from GitHub, then `cluster-up` waits
  for Gitea, pushes the current branch to it and points the root app at it.
  Details: README, *Choosing the Hub's git server*.

`make test` only reads the cluster your kubeconfig points at. It waits up
to 20 minutes for the Baseline (`BASELINE_SETTLE_TIMEOUT=30m make test` to
change that) and passes as soon as it holds. A failure names each offending
Application and alert, plus stuck pods as evidence. Its pure parts run
without a cluster: `go test ./test -ginkgo.label-filter=unit`.

To see what a target would do first, dry-run it: `make -n cluster-up`.
Beware: `make -n` still runs every recipe line that calls `$(MAKE)`, so the
`cluster-*` targets still create their tofu workspace if it is missing (and
select it back afterwards); the nested `make -C tf apply` only prints.

### Variants

| Cluster | Bring up | Notes |
| --- | --- | --- |
| kind-olm (`argocd-conductr`) | `make cluster-olm-up` | The OLM flavor, on its own Gitea; tofu workspace `olm`, `terraform-batman.tfvars`. Point the Gitea targets at it with `HUB_CLUSTER=argocd-conductr`. No Baseline: `make test` fails only its Argo CD server check, which expects the helm release's name. |
| Workload Cluster (`argocd-conductr-workload`) | `make cluster-workload-up`, then `make kargo-connect` | The pull-model second cluster, from the same `GIT_SERVER` as the Hub; `kargo-connect` wires its Kargo shard to the Hub. See [`kargo-promotion.md`](./kargo-promotion.md). |
| vind (experimental) | `make vind-up` | The helm flavor on vCluster in Docker instead of kind: the `vcluster` CLI creates the cluster, the OpenTofu module consumes it in external-cluster mode; reads GitHub. Needs the `br_netfilter` kernel module. See [`vind.md`](./vind.md). |

## Change

**Purpose:** get a committed change onto a running cluster and check it —
the Change loop.
**Acts on:** the Git server the Hub reads (its Gitea by default), and
through Argo CD the Hub itself.
**Main checkout only:** yes: whatever lands on the Tracked branch of that
Git server is what the Hub runs.
**Needs:** a Hub from Bring up.

```sh
# edit manifests, commit, then:
make gitea-push    # the Hub's Gitea (the default Git server)
make test          # the Baseline still holds
```

On a Hub that reads GitHub (`make cluster-up GIT_SERVER=github`), push
instead: `git push origin wip`. Argo CD then picks the commit up on its
next poll rather than within seconds.

**Done when:** the changed Applications are Synced at the new commit and
`make test` passes.

`gitea-push` pushes the current branch, whatever its name, as the Tracked
branch (`wip`, named in `envs/`) through a temporary clone that rewrites the
repo URLs under `envs/` to Gitea; your checkout and GitHub keep the GitHub
URL. On first use it creates the repo, a push hook that tells Argo CD about
each push, and seeds Gitea's `rendered` and `stage/*` branches from GitHub.
Details: README, *Choosing the Hub's git server*. kind-olm has its own
Gitea: add `HUB_CLUSTER=argocd-conductr`.

State changes go through this loop, not `kubectl apply` (`AGENTS.md`).
To make every env follow another branch in git, `make set-gitops-rev
REV=<branch>` rewrites the Tracked branch under `envs/`; it leaves the
`rendered` branch, chart pins and the Workload Cluster's `stage/cluster-prod`
alone.

## Switch git server

**Purpose:** point a running Hub at another Git server without rebuilding it.
**Acts on:** the Hub's root Application (and the target Git server, when
you push to it first).
**Main checkout only:** yes.
**Needs:** a running Hub; the target server holds the Tracked branch.

```sh
make gitops-switch TO=github   # back to GitHub (the checkout's repo URL)
make gitops-switch TO=gitea    # back to the Hub's Gitea
make gitea-hub                 # a Hub on GitHub onto its Gitea: wait, push, switch
```

**Done when:** the root Application shows the new repo URL and syncs.

Another server takes two steps: push with `make gitops-push PUSH_URL=…
REPO_URL=…` (`REPO_URL` is what Argo CD reads), then `make gitops-switch
TO=<REPO_URL>`, or `make cluster-up GIT_SERVER=<REPO_URL>` for a new Hub.
All of these act on `HUB_CLUSTER` (default the Hub; `argocd-conductr` for
kind-olm). Why the push rewrites URLs, and what a rebuild does to Gitea:
README, *Choosing the Hub's git server*.

## Tear down

**Purpose:** remove a cluster and forget its OpenTofu state, so the next
Bring up starts clean.
**Acts on:** the chosen cluster. With the default Git server, the Hub's
Gitea goes with it: Kargo's `rendered` and `stage/*` branches restart from
GitHub's copies on the next Bring up (README, *Choosing the Hub's git
server*).
**Main checkout only:** yes.
**Needs:** nothing beyond the Main checkout's tofu state.

```sh
make cluster-down                  # the Hub
make cluster-down CLUSTER=olm      # kind-olm
make cluster-down CLUSTER=workload # the Workload Cluster
make vind-down                     # vind: tofu state, vcluster, exported kubeconfig
```

**Done when:** `kind get clusters` no longer lists the cluster.

`cluster-down` runs `make -C tf quick-destroy` in the cluster's tofu
workspace: it deletes the kind node, then the state — faster than a full
`tofu destroy`, and nothing outside the node needs cleaning up.
