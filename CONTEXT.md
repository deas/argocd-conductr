# Argo CD Conductr

A self-managed GitOps platform: Argo CD deploys a Kubernetes platform and its
workloads from this repo, on local clusters first.

## Language

The promotion terms below (Stage, Gate, Freight, Promotion, Tracked branch,
Release) follow [ADR 0002](./docs/adr/0002-one-branch-one-pipeline.md).
`main` is already the only long-lived branch and `orders` one app on one
overlay; until `promotion-gitops` Tickets 17 and 18 land, the tree still has
[ADR 0001](./docs/adr/0001-stage-propagation.md)'s whole-env pipeline, with
`stage/cluster-test`.

### Clusters

**Hub**:
The default cluster: runs the full platform and the Kargo control plane,
always reads `main`, and is the first Stage (`cluster-test`).
_Avoid_: management cluster, control cluster

**Workload Cluster**:
The second cluster: pulls everything it runs, control plane included, from
its Gate, and is the `cluster-prod` Stage.
_Avoid_: spoke, managed cluster

**Env**:
A cluster class plus a bootstrap flavor (e.g. `kind-helm`); names the set of
Argo CD bootstrap manifests a cluster starts from.
_Avoid_: environment (when you mean a stage)

**Cluster Class**:
The kind of cluster a component overlay targets (e.g. `kind`), shared by all
flavors of that class. Clusters differ by Env and Cluster Class only: no
folder is named after a Stage.

**Bootstrap Flavor**:
How the platform's operators get installed on a cluster class: `olm` or `helm`.
The `helm` flavor is the Hub's; the `olm` flavor, once the stand-in for
OpenShift, has no Baseline, like OpenShift.

**Target Platform**:
A kind of cluster the repo supports. kind is the primary one and has a
Baseline; OpenShift (`crc`) is secondary, supported without one.

**Stage**:
A position a change moves through, held by a cluster (`cluster-test` →
`cluster-prod`); never an env or a folder. Only a Promotion moves a change
to the next Stage.

**Freight**:
A `main` commit a Kargo Warehouse picked up; the unit a Stage is promoted to.

**Promotion**:
Moving a Stage to a Freight. Into the Hub it writes nothing and only checks
the Hub's apps at that commit; into any other cluster it moves the Gate.
_Avoid_: deploy, release (a Release is the push of `main`)

**Core Component**:
A component the Hub always runs because the platform needs it. Any other
component is on the Hub only while a claimed Ticket backs it.
_Avoid_: default component, standard stack

**Trial**:
A component or flow on the Hub that a claimed Ticket backs but the Baseline
does not depend on (e.g. Kargo promotion). It comes up with every cold
rebuild, yet the Hub is healthy without it. It may graduate to Core
Component.
_Avoid_: optional, beta, experiment (the sibling ka0s uses that word for
Litmus chaos experiments)

**Shared Component**:
A component this repo and a sibling both run; pinned to the same exact
version in both.
_Avoid_: common component

**Gate**:
The branch a cluster other than the Hub reads instead of `main`:
`stage/<stage>`, always an older commit of `main`. Promotions move it; a
human may, with a ref push, when Kargo is down. The Hub has none.
_Avoid_: stage branch, rendered branch

### Workflow

**Main checkout**:
The human's clone of the repo; the only copy that owns the running clusters
and their state.
_Avoid_: primary repo, main worktree

**Tracked branch**:
The branch a cluster reads: `main` on the Hub, its Gate on any other
cluster. Git names it, and it does not change with the branch a human works
on.
_Avoid_: target branch, deploy branch

**Release**:
`git push origin main`, after the Baseline passed on the Hub. GitHub's
`main` is what a fresh clone boots from.
_Avoid_: squash, flip

**Git server**:
Where a cluster reads the repo from: the Hub's in-cluster Gitea (the
default) or GitHub. Unreleased work reaches a cluster only through Gitea,
which receives the checked-out branch as `main`.
_Avoid_: remote, origin

**Change loop**:
Edit, commit, push to the Git server, let Argo CD sync, check the Baseline.
_Avoid_: fast loop

### Health

**Baseline**:
The state a fresh clone plus only the documented Out-of-git Inputs reaches by
itself: every Argo CD app Synced and Healthy and no alert firing except
`Watchdog`, with no accepted stragglers.
_Avoid_: known stragglers, mostly green

**Out-of-git Input**:
Something a cluster can use that a clone cannot carry, such as an owner's
sealed-secrets key (`secret-sealed-secrets.yaml`). The Baseline needs none:
a fresh clone reaches it alone. Never a cloud account.
_Avoid_: prerequisite, credentials (when you mean the whole set)

**Sync Rehearsal**:
Applying everything an Env's Argo CD apps deploy, the way Argo CD would sync
them from scratch, to a throwaway API server with no controllers. Passing
proves the API server accepts the Env, not that it runs: evidence short of
the Baseline, never a substitute for it.
_Avoid_: dry-run, e2e test, integration test
