# Argo CD Conductr

A self-managed GitOps platform: Argo CD deploys a Kubernetes platform and its
workloads from this repo, on local clusters first.

## Language

### Clusters

**Hub**:
The default cluster: runs the full platform, the Kargo control plane and the
`cluster-test` stage.
_Avoid_: management cluster, control cluster

**Workload Cluster**:
The second cluster that pulls its own config from git and is the
`cluster-prod` stage.
_Avoid_: spoke, managed cluster

**Env**:
A cluster class plus a bootstrap flavor (e.g. `kind-helm`); names the set of
Argo CD bootstrap manifests a cluster starts from.
_Avoid_: environment (when you mean a stage)

**Cluster Class**:
The kind of cluster a component overlay targets (e.g. `kind`), shared by all
flavors of that class.

**Bootstrap Flavor**:
How the platform's operators get installed on a cluster class: `olm` or `helm`.
The `helm` flavor is the Hub's; the `olm` flavor, once the stand-in for
OpenShift, has no Baseline, like OpenShift.

**Target Platform**:
A kind of cluster the repo supports. kind is the primary one and has a
Baseline; OpenShift (`crc`) is secondary, supported without one.

**Stage**:
A promotion step a change moves through (`test` → `prod`); never an env.
Only Kargo moves a change between stages (docs/adr/0001-stage-propagation.md).

**Freight**:
A `wip` commit a Kargo Warehouse picked up; the unit a Stage is promoted to.

**Rendered Config**:
An app's flat YAML for one stage, written by a promotion to
`rendered/apps/<app>/<stage>/` on the machine-owned `rendered` branch.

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
A branch only promotions write, which a cluster reads instead of `wip`.
Narrowed on the Hub while Kargo is a Trial: only `reflector` reads
`stage/cluster-test`.

### Workflow

**Main checkout**:
The human's clone of the repo; the only copy that owns the running clusters
and their state.
_Avoid_: primary repo, main worktree

**Tracked branch**:
The branch the Hub's control plane and infra apps follow (currently `wip`).
_Avoid_: target branch, deploy branch

**Git server**:
Where a cluster reads the repo from: the Hub's in-cluster Gitea (the
default) or GitHub.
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
