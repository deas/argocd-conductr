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
make check-tickets                          # no Ticket can run a shell command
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
flux-conductr's `main` on GitHub, as `test/shared-components.yaml` locates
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

The unit tests include the tracked-branch guard. On every branch,
worktrees included, every tracked-branch pin must name `main`, the only long-lived
branch ([ADR 0002](./adr/0002-one-branch-one-pipeline.md)):
`revision:`/`targetRevision:` under `envs/`, its `app-root.tmpl.yaml` and
the Kargo Warehouses' `branch:`. A pin naming another branch would re-point
a Hub that syncs it.

## Bring up

**Purpose:** a cluster from nothing — kind node, cilium, Argo CD, root app —
that then manages itself from git.
**Acts on:** a new kind cluster; with the default Git server, also the
Hub's in-cluster Gitea.
**Main checkout only:** yes.
**Needs:** the tools (`make install-tools`) and Docker. No key: an owner's
sealed-secrets key at `secret-sealed-secrets.yaml` (repo root, gitignored)
is applied when it exists (README, *Secrets*).

```sh
make cluster-up    # the Hub (helm flavor), reading its in-cluster Gitea
make test          # the Baseline check (and the unit tests)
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

### Record it

The README's GIF of this loop is rendered from a recording,
`assets/bring-up.cast`. To record it again (Main checkout only):

```sh
make cluster-down        # recording refuses while a Hub exists, even a stopped one
make record-bring-up     # runs assets/bring-up.sh: cluster-up, the apps settling, make test
make render-recordings   # every assets/*.cast to its GIF; needs no cluster
```

A failed run leaves the old `.cast` in place; a good one leaves the new Hub
running. `render-recordings` prints each GIF's speed and real duration: put
them in the README's caption. The session records only the progress lines of
`make cluster-up`, whose full output holds the cluster's private key; read
the `.cast` before you commit it. The `render-recordings` command, with its
colours, font and `agg`, is not in this repo: it comes from the maintainer's
[dotfiles](https://github.com/deas/dotfiles).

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
instead: `git push origin main`, which is also the Release. Argo CD then picks the commit up on its
next poll rather than within seconds.

**Done when:** the changed Applications are Synced at the new commit and
`make test` passes.

`gitea-push` pushes the current branch, whatever its name, as the Tracked
branch (`main`, named in `envs/`) through a temporary clone that rewrites the
repo URLs under `envs/` to Gitea; your checkout and GitHub keep the GitHub
URL. On first use it creates the repo, a push hook that tells Argo CD about
each push. It also creates the Gates the Envs read (`stage/cluster-prod`)
when Gitea lacks them, at the commit it just pushed.
Details: README, *Choosing the Hub's git server*. kind-olm has its own
Gitea: add `HUB_CLUSTER=argocd-conductr`.

Before anything leaves the checkout, `gitea-push` runs the Sync Rehearsal
of the Env that Hub runs (kind-helm, or kind-olm on `argocd-conductr`) on the
committed HEAD (`tools/rehearse-commit`): uncommitted changes are not what
gets pushed, so they are not what it checks. A failing Rehearsal stops the
push with its report. `REHEARSAL=skip make gitea-push` pushes anyway and
says so. `make cluster-up` and the Kargo demos push through `gitea-push`,
so they are gated too.

`make record-change-loop` records this loop on the running Hub
(`assets/change-loop.sh`), and `make record-refused-push` a commit the Sync
Rehearsal stops (`assets/refused-push.sh`), each into the `.cast` of the same
name; `make render-recordings` then renders the README's GIFs, as in Bring
up. Each first pushes the checkout's HEAD and checks the Baseline, makes its demo commit in
a temporary clone, and pushes HEAD again at the end, also on failure: your
branch never sees the commit. The Change loop's stays in the history of the
Hub's Gitea and, with Kargo set up, becomes Freight like any other.

State changes go through this loop, not `kubectl apply` (`AGENTS.md`).
Every branch names `main` as the Tracked branch, so a worktree's branch or a
merge never re-points the Hub.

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

**Purpose:** move a commit of `main` through Kargo's stages, `cluster-test`
(the Hub, no Gate) → `cluster-prod` (the Workload Cluster), whole clusters,
control plane included
([ADR 0002](./adr/0002-one-branch-one-pipeline.md)). Kargo is a Trial.
**Acts on:** the Git server the Hub reads (Kargo moves the Gate
`stage/cluster-prod`), the Hub and the Workload Cluster. The demo also
commits and pushes a version bump to the Tracked branch.
**Main checkout only:** yes.
**Needs:** a Hub, the Workload Cluster and `make kargo-connect`. On a Hub that reads GitHub, `GITHUB_USERNAME` and
`GITHUB_PAT` with push rights.

```sh
make kargo-setup          # Kargo project, stages and git credentials
make kargo-cluster-demo   # Hub -> Workload Cluster, then a rollback
```

**Done when:** the demo exits successfully: the new version ran in
`orders` on the Workload Cluster, and the rollback brought the one before
back.

To move the Gate by hand (Kargo down, or a promotion broke the shard):
`git push <server> <sha>:refs/heads/stage/cluster-prod --force`, details in
[`kargo-promotion.md`](./kargo-promotion.md).

`make record-promotion` records the demo (`assets/promotion.sh`) into
`assets/promotion.cast`, from a temporary clone like the recordings in
Change: your `main` never sees the version bump. It refuses until
`cluster-prod` has had a Freight to roll back to; after a Hub rebuild,
promote one first, or run `make kargo-cluster-demo` once, which does commit a
bump to your `main`.

Run `make kargo-setup` again after a Hub rebuild or `make gitops-switch`.
How promotion works and why: [`kargo-promotion.md`](./kargo-promotion.md)
and [ADR 0002](./adr/0002-one-branch-one-pipeline.md). What the Workload
Cluster stands in for, and what a real production cluster would change:
[`path-to-production.md`](./path-to-production.md).

## Release

**Purpose:** publish what the Hub runs: `main` on GitHub.
**Acts on:** GitHub's `main`, and with it CI and any Hub that reads GitHub.
**Main checkout only:** yes, because it releases what the Main checkout's
Hub has checked.
**Needs:** a Hub on the commit to release (Change).

```sh
make test               # the Baseline holds on the commit
git push origin main
```

**Done when:** `origin/main` is that commit and CI is green on it.

`main` is the only long-lived branch
([ADR 0002](./adr/0002-one-branch-one-pipeline.md)): there is no squash and
no pin to rename. A worktree's branch merges into `main` without a rebase.

## Tear down

**Purpose:** remove a cluster and forget its OpenTofu state, so the next
Bring up starts clean.
**Acts on:** the chosen cluster. With the default Git server, the Hub's
Gitea goes with it, and with it promotion state: the next `make
gitea-push` starts the Gate at the new `main` (README, *Choosing the Hub's
git server*).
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
