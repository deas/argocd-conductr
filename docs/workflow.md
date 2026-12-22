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

**Which kube context.** No loop relies on the current kube context, which
`cluster-workload-up` moves to the Workload Cluster and a destroyed
cluster can leave dangling. The Hub-side targets (`kargo-*`, `argocd-*`,
`make test`) act on `HUB_CONTEXT`, which defaults to `kind-$HUB_CLUSTER`
(`kind-argocd-conductr-helm`; `HUB_CLUSTER=argocd-conductr` for kind-olm).
Set `HUB_CONTEXT` only for a Hub kind did not create. The Gitea and
`gitops-switch` targets act on `kind-$HUB_CLUSTER`, the Workload Cluster's
on `kind-argocd-conductr-workload`, and `cluster-*` on the cluster it names.

## Static checks

**Purpose:** catch mistakes before a commit, without a cluster.
**Acts on:** nothing.
**Main checkout only:** no — the one loop any checkout runs end to end.
**Needs:** the tools (`make install-tools`).

```sh
make fmt                                    # tofu fmt --check
make lint                                   # go vet + tflint
make gator-verify                           # Gatekeeper constraint tests (kind-olm)
make policy-check                           # Kyverno Deny policies against the Hub's render
make test-prom-rules                        # promtool tests of the Prometheus rules
go test ./test -ginkgo.label-filter=unit    # unit tests, incl. the docs' make targets
make shared-pins                            # Shared Component pins match flux-conductr's
make rehearsal REHEARSAL_ENV=<env>          # Sync Rehearsal, default the Hub's Env
```

**Done when:** all of them pass — the same checks CI runs: the Pull
Request workflow runs the first seven, the test workflow rehearses
kind-helm, kind-olm, vind-helm and workload, one job each.

`make policy-check` renders the Hub's Env and runs the Kyverno Deny
policies (`apps/infra/kyverno-policies`) against every object, with the
Kyverno CLI: what admission would refuse at sync, before the push. The
helm flavors run Kyverno; kind-olm keeps Gatekeeper, which
`make gator-verify` checks.

`make shared-pins` reads each Shared Component's pin here and in
flux-conductr's `wip` on GitHub, as `test/shared-components.yaml` locates
them, and fails on any that differ or are gone. This repo is the reference,
so a mismatch is a Ticket in flux-conductr unless the bump belongs here.

`make rehearsal` is the Sync Rehearsal (`CONTEXT.md`): it renders the Env
with `tools/render-env.sh`, applies it to a throwaway API server (envtest,
pinned in `.tool-versions`) the way Argo CD would sync it from scratch, and
fails naming every app and object the API server refuses. A CR whose CRD is
in no render fails unless the Env's runtime-CRD list
(`test/rehearsal/runtime-crds/<env>.yaml`) names it with the reason; such
CRs are reported "not checked", and an entry no CR uses fails. Passing is
evidence short of the Baseline, never a substitute for it.
`tools/render-env.sh <env> <dir>` only renders, one directory per Argo CD
app with its sync options; the format is in the script's header.

The unit tests include the tracked-branch guard. On `main` or `wip` (in
CI, a PR's target branch), every tracked-branch pin must name that branch:
`revision:`/`targetRevision:` under `envs/`, its `app-root.tmpl.yaml` and
the Kargo Warehouses' `branch:`. A raw `wip` → `main` merge fails it
instead of re-pointing a Hub that tracks `main`. Any other branch skips it.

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
make gitea-push    # Sync Rehearsal of the commit, then the Hub's Gitea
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

Before anything leaves the checkout, `gitea-push` runs the Sync Rehearsal
of the Env that Hub runs (kind-helm, or kind-olm on `argocd-conductr`) on the
committed HEAD (`tools/rehearse-commit`): uncommitted changes are not what
gets pushed, so they are not what it checks. A failing Rehearsal stops the
push with its report. `REHEARSAL=skip make gitea-push` pushes anyway and
says so. `make cluster-up` and the Kargo demos push through `gitea-push`,
so they are gated too.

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

## Promote

**Purpose:** move a change through Kargo's stages — `test` → `prod` for
`orders`, `cluster-test` (the Hub) → `cluster-prod` (the Workload Cluster)
for the whole `apps/` tree. Kargo is a Trial.
**Acts on:** the Git server the Hub reads (Kargo writes the `rendered` and
`stage/*` branches), the Hub and, for the cluster pipeline, the Workload
Cluster. The demos also commit and push a version bump to the Tracked
branch.
**Main checkout only:** yes.
**Needs:** a Hub; for the cluster pipeline the Workload Cluster and `make
kargo-connect`. On a Hub that reads GitHub, `GITHUB_USERNAME` and
`GITHUB_PAT` with push rights.

```sh
make kargo-setup          # Kargo project, stages and git credentials
make kargo-demo           # orders: test -> prod
make kargo-cluster-demo   # whole env: Hub -> Workload Cluster
```

**Done when:** the demo exits successfully: the new version runs in
`orders-prod` on the Hub, or in `orders` on the Workload Cluster.

Run `make kargo-setup` again after a Hub rebuild or `make gitops-switch`.
How promotion works and why: [`kargo-promotion.md`](./kargo-promotion.md)
and [ADR 0001](./adr/0001-stage-propagation.md).

## Release to main

**Purpose:** make `main` the latest `wip`, as one commit, without `main`
ever naming `wip`.
**Acts on:** local `main` only; the push is a separate, deliberate step.
**Main checkout only:** no for the squash and its checks; yes for pointing
a Hub at `main`.
**Needs:** a clean working tree on `wip`, local `wip` and `main` branches.

```sh
make squash-to-main      # one commit on local main: wip's files, pins switched to main
git switch main          # then the Static checks, the guard included
git push origin main
git switch wip
```

**Done when:** `git diff wip main` shows only tracked-branch pins, the
Static checks pass on `main`, and `origin/main` is that commit.

`make squash-to-main` (`tools/squash-to-main`) takes `wip`'s files with
`git read-tree`, which cannot conflict, unlike `git merge --squash` against
the previous squash. It runs `make set-gitops-rev REV=main`, switches the
Kargo Warehouses' `branch:`, and commits only if nothing but those pins
differs from `wip`. The commit names the `wip` commit it squashes. The
script never pushes, and returns to the branch it started on.

Two rules keep this working:

- Nothing is committed to `main` but these squashes: the next squash
  overwrites anything else. Fix on `wip`, then squash again.
- `main` is never merged into `wip`.

To validate `main` on a kept Hub, push it and re-point the root app; the
root then keeps itself on `main`, because `main`'s `app-root.yaml` names it:

```sh
git switch main && make gitea-push && make kargo-setup
kubectl --context kind-argocd-conductr-helm -n argocd patch application root \
  --type merge -p '{"spec":{"source":{"targetRevision":"main"}}}'
```

Back: the same from `wip`, with `"targetRevision":"wip"`. A Hub that reads
GitHub needs `git push origin main` instead of `make gitea-push`. A new Hub
brought up from a `main` checkout tracks `main` from the start.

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

**Done when:** `kind get clusters` no longer lists the cluster, and the
kubeconfig has no context for it (`kubectl config get-contexts`).

`cluster-down` runs `make -C tf quick-destroy` in the cluster's tofu
workspace: it deletes the kind node, then the state — faster than a full
`tofu destroy`. It then drops the cluster's kubeconfig entries
(`tools/forget-kube-context`), unsetting the current context if it named
the cluster.

## Operate

Not a loop: tools for looking at, or briefly holding, a running Hub (Main
checkout only).

- `make argocd-admin-login` — log the `argocd` CLI in as admin
  (`make argocd-initial-admin-password` shows the password).
- `make argocd-disable-sync` / `make argocd-enable-sync` — pause and
  resume automated sync of every app, e.g. while debugging by hand.
- `make show-alerts` — the alerts firing in Alertmanager.
- `make image-summary` — the images running, by count.

Every other target (keys and secrets, CA and OpenShift, repo URL
rewrites, …) is one-off setup or for the secondary platform: `make` lists
them with a line each.
