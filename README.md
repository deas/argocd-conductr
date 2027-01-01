<!-- Improved compatibility of back to top link: See: https://github.com/othneildrew/Best-README-Template/pull/73 -->

<a id="readme-top"></a>

<!-- PROJECT SHIELDS -->
<!--
*** I'm using markdown "reference style" links for readability.
*** Reference links are enclosed in brackets [ ] instead of parentheses ( ).
*** See the bottom of this document for the declaration of the reference variables
*** for contributors-url, forks-url, etc. This is an optional, concise syntax you may use.
*** https://www.markdownguide.org/basic-syntax/#reference-style-links
-->
<!--
[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
-->
<!--
[![Issues][issues-shield]][issues-url]
[![MIT License][license-shield]][license-url]
-->

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <!--a href="https://github.com/deas/argocd-conductr">
    <img src="images/logo.png" alt="Logo" width="80" height="80">
  </a-->

<h3 align="center">Argo CD Conductr - GitOps Everything 🧪</h3>

  <p align="center">
    <!--project_description
    <br /-->
    <!--a href="https://github.com/deas/argocd-conductr"><strong>Explore the docs »</strong></a>
    <br /-->
    <br />
    <!-- a href="https://github.com/deas/argocd-conductr">View Demo</a>
    ·
    -->
    <a href="https://github.com/deas/argocd-conductr/issues/new?labels=bug&template=bug-report---.md">Report Bug</a>
    ·
    <a href="https://github.com/deas/argocd-conductr/issues/new?labels=enhancement&template=feature-request---.md">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <!--ul>
        <li><a href="#built-with">Built With</a></li>
      </ul-->
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#usage">Installation</a></li>
        <li><a href="#secrets">Secrets</a></li>
        <li><a href="#quick-sync-experiments-with-the-in-cluster-gitea">In-cluster Gitea</a></li>
        <li><a href="#choosing-the-hubs-git-server">Choosing the Hub's git server</a></li>
      </ul>
    </li>
    <li><a href="#plans">Plans</a></li>
    <li><a href="#known-issues">Known Issues</a></li>
    <li><a href="#references">References</a></li>
    <li><a href="#license">License</a></li>
    <!--
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
    -->
  </ol>
</details>

<!-- ABOUT THE PROJECT -->

## About The Project

<!--
[![Product Name Screen Shot][product-screenshot]](https://example.com)
-->
<!--
Here's a blank template to get started: To avoid retyping too much info. Do a search and replace with your text editor for the following: `github_username`, `repo_name`, `twitter_handle`, `linkedin_username`, `email_client`, `email`, `project_title`, `project_description`

-->

The primary goal of this project is a fast feedback cycle for Argo CD based [GitOps](https://gitops.tech) development, covering the full cycle from a change on localhost up to production via promotion, if you want to. Observability follows from that goal: it is how issues get detected early. It also supports security, the other major goal. Experimentation and production should not conflict.

**Try it now.** Every `kind` cluster here is fully functional on your
machine alone: no cloud account, external git server, DNS or load balancer,
and no key or secret to ask anyone for. All it needs is Docker, the tools and
internet access to pull images and charts:

```sh
git clone https://github.com/deas/argocd-conductr && cd argocd-conductr
mise install
make cluster-up   # a single-node kind Hub, Argo CD deploying everything from git
make test         # the Baseline: every app Synced/Healthy, no alert firing
```

The change process starts at localhost. Hence, we consider `kind` experience very important. Given that, some elements may be useful in CI context. Most things, should play nice productive environments as well.

The project started out using `kind` for fast iteration against OpenShift in production. OpenShift is less of a primary target these days: full cluster rebuild cycles there are/were too slow. `kind` (the Hub) is where things get built and verified; the OpenShift-specific bits (`openshift-*` namespaces, the OLM flavor, the [`openshift`](./docs/plans/openshift) Plan) stay, but no longer drive decisions.

<!-- https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/organizing-information-with-collapsed-sections -->
<details>
<summary>Recording: from nothing to a Hub that meets its Baseline 🪄🎩🐰
</summary>

`make cluster-up`, the Argo CD apps becoming Synced and Healthy, then
`make test`. Played at 6×: 5½ minutes in real time, with warm
[registry caches](#secrets); a first run without them takes about 10. The
output of `make cluster-up` is cut to its progress lines.

![A cold Hub bring-up, ending with the Baseline check passing](./assets/bring-up.gif)

</details>

### Goals

Speed and security come first; stability follows from them.

- Fast feedback: a short cycle from localhost to production 🚀 (the primary goal)
- Security: never traded for speed
- Stability: small changes and fast recovery, not slowing down
- Observability, serving all three: fail early and loud (notifications), and see what security needs to see
- Scalability
- Simplicity (yes, really)
- Composability
- Target `kind` first, and vanilla `Kubernetes`; Openshift (including `crc`) is secondary

### How it works

1. **Bring up.** `make cluster-up` has OpenTofu create a single-node `kind`
   cluster, install Cilium and Argo CD, and apply the root app. From there
   Argo CD deploys everything from git, itself included: root app →
   ApplicationSets → one app per component.
2. **Change.** Edit, commit, `make gitea-push`. The push first runs the
   **Sync Rehearsal**: it renders what the Hub's apps deploy and applies it
   to a throwaway API server, and refuses a commit that would not sync. Then
   it pushes to the Hub's in-cluster Gitea, and Argo CD syncs within seconds.

   <details open>
   <summary>Recording: a change on the Hub 9 seconds after the push</summary>

   A fifth `orders` replica: edit, commit, `make gitea-push`, `make test`.
   Played at 2×: 77 seconds in real time, about 25 of them the Sync
   Rehearsal. The output of `make gitea-push` is cut to its progress lines.

   ![The Change loop: edit, commit, push, the Hub follows, the Baseline holds](./assets/change-loop.gif)

   </details>

   <details>
   <summary>Recording: a commit that would not sync never leaves the checkout</summary>

   `replicas: "5"`, a quoted number: kustomize accepts it, the Sync Rehearsal
   does not, and names the app, the object and the field. Played at 2×: 61
   seconds in real time. The output of `make gitea-push` is cut to its
   progress lines and the report.

   ![A refused push: the Sync Rehearsal names the bad field, the Hub is untouched](./assets/refused-push.gif)

   </details>

3. **Check.** `make test` checks the **Baseline**: every Argo CD app Synced
   and Healthy, and no alert firing except `Watchdog`.
4. **Release.** `git push origin main`, once the Baseline passed. `main` is
   the only long-lived branch: what the Hub ran is what GitHub gets, and what
   a fresh clone boots from ([ADR 0002](./docs/adr/0002-one-branch-one-pipeline.md)).
5. **Promote** (a Trial). Kargo promotes a commit of `main` the Hub ran
   to a second, Workload Cluster, its control plane included: it moves that
   cluster's Gate, `stage/cluster-prod`, to the commit. The Gate is always
   an older `main`. [The path to production](./docs/path-to-production.md)
   explains what the Workload Cluster stands in for, and what isn't there
   yet.

   <details>
   <summary>Recording: a commit promoted to the Workload Cluster, and rolled back (a Trial)</summary>

   `make kargo-cluster-demo` bumps the `orders` version. The Hub syncs and
   verifies the commit, a promotion moves the Gate, the Workload Cluster
   follows, and a second promotion moves it back. Played at 2×: 84 seconds in
   real time, on two clusters that were already up. The output is cut to the
   demo's own log.

   ![A promotion from the Hub to the Workload Cluster, and its rollback](./assets/promotion.gif)

   </details>

CI runs the same static checks on GitHub: the Sync Rehearsal of every env,
the policy checks and the alert rule tests ([`docs/workflow.md`](./docs/workflow.md)).

**Observability** is kube-prometheus-stack (Prometheus, Alertmanager),
Grafana and metrics-server; components bring their own ServiceMonitors,
alert rules and dashboards (for example `ArgoCDAppOutOfSync`). A firing
alert fails the Baseline: that is how a change that syncs but breaks
something gets caught. Alerts do not leave the cluster yet: Alertmanager
routes to a `null` receiver, and Argo CD Notifications has a Slack service
but no subscriptions.

**Security**:

- Secrets: nothing secret lives in git. The Hub makes its own CA and
  credentials in the cluster; Sealed Secrets is there for yours
  ([Secrets](#secrets)).
- Admission: Kyverno policies guard the `orders` stages on the helm flavors
  (a Trial), Gatekeeper on `kind-olm`. `make policy-check` runs the Kyverno
  Deny policies against what the Hub renders, in CI too.
- Runtime: Tetragon watches the `orders` namespaces (a Trial, `kind-helm`).
- Gitea's admin credentials are the chart defaults: a local throwaway, fine
  for `kind` only.

### Non Goals

### Decisions

Stage propagation is hard. Folders, branches, repos, ... you name it. All those come with pros and cons and it ends up being a tradeoff. Apparently, it is so hard that a dedicated project [kargo](https://kargo.io) was born to solve it. Long story short:

We started out mapping stages to folders (`envs/<env>`) on a single long lived branch. That no longer holds: an env now names a cluster class and bootstrap flavor, never a stage, and [kargo](https://kargo.io) moves changes between stages. We follow [effective processes for monorepos](https://github.com/akuity/kargo/discussions/3203#discussioncomment-11718663): humans still edit a single long lived branch, no folder is named after a stage, and Kargo only moves machine-owned branches: each cluster after the Hub reads its Gate (`stage/<stage>`), an older commit of `main`, and a promotion moves the Gate. The Hub is the first stage and reads `main`. It runs on the hub as a Trial. `main` is the only long-lived branch: there is no working branch to merge from, and a Release is `git push origin main` after the Baseline passed. History, decision and direction: [ADR 0002](./docs/adr/0002-one-branch-one-pipeline.md), which supersedes [ADR 0001](./docs/adr/0001-stage-propagation.md); mechanics: [`docs/kargo-promotion.md`](./docs/kargo-promotion.md).

We use single level environment staging with one cluster per environment. We do not use names and namespaces in this context, and we don't even dare to do multi-tenancy in a single cluster (OLMv1 drops it). This should help with isolation, loose coupling, support the cattle model and keep things simpler. We want cluster scoped staging. Using another nested level introduces issues ("Matrjoschka Architecture").

We prefer Pull over Push.

We focus on one "Platform Team" managing many clusters using a single repo. It should enable ArgoCD embedding for Application verticals.

Following the App of Apps pattern, each env has a root `Application` (`envs/<env>/app-root.yaml`; the default hub uses [`envs/kind-helm`](./envs/kind-helm), the OLM flavor [`envs/kind-olm`](./envs/kind-olm)). The root app kicks off various `ApplicationSets` covering similarly shaped (e.g. `helm`/`kustomize`) apps hosted in [`apps`](./apps). Within that folder, we do not want Argo CD resources. This helps with separation and quick testing cycles.

OLM footprint has a bigger footprint than helm and it comes with its own set of issues as well. It is higher level and way more user friendly. With some components (e.g. Argo CD, Loki, LVM) `helm` is the second class citizen. With others (e.g. Rook), it's the opposite. We prefer first class citizens. Hence, the `kind-olm` flavor brings in OLM when it is not there initially (such as on `kind`). The default hub cluster (`make cluster-up`) runs the olm-less `kind-helm` flavor, which replaces the OLM-provided operators with helm charts.

### Opinions

- YAML at scale is ... terrible. Unfortunately, there is no way around.
- CI/CD usually comes with horrible DX: “.. it’s this amalgamation of scripts in YAML tied together with duct tape.”
- CI/CD should enable basic inner loop local development. Should not be `git commit -m hoping-for-the-best && git push`
- Naming ... is hard
- Joining clusters is hard (e.g. Submariner)
- Beware of Magic 🎩🪄🐰 (e.g. Argo CD helm release changes when Prometheus CRDs become available)
- Beware of helm shared values or kustomize base. We deploy `main` and shared bits kick in on all environments.
- Versions/Refs: Pin or Float? It depends. We should probably pin things in critical environments and keep things floating a bit more elsewhere
- Don't try too hard modeling deps and ordering. Failing to start a few times can be perfectly fine. Honor this modeling your alerts.
- We should propagate to production frequently.
- Rebuilding whole things automatically from scratch matters a lot. Drift kicks in fast and it helps with Recovery.
- Bootstrapping OLM is painful - thanks god, there is a [helm chart](https://github.com/CloudTooling/k8s-olm) these days.
- Using Kubernetes bits in Terraform (e.g. `helm`, `kustomize`, `kubectl`, `kubernetes` providers), only use the bare minimum (because deps are painful)

### Features

The hub's **Core Components** (see [`CONTEXT.md`](./CONTEXT.md)) — everything a
fresh `make cluster-up` brings up Synced and Healthy:

- Argo CD (self managed), with Notifications (no subscriptions yet)
- Cilium (without kube-proxy)
- Envoy Gateway: the `hub` Gateway, with an HTTPRoute to Argo CD
  (LoadBalancer IP from
  [cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind),
  which `make cluster-up` starts on the host)
- cert-manager
- Sealed Secrets (SOPS is supported too)
- Gatekeeper with the gatekeeper-library on `kind-olm`; the helm flavors run
  Kyverno instead (a Trial, below)
- kube-prometheus-stack, grafana-operator and metrics-server
- reflector
- Argo Rollouts: `orders` runs as a canary Rollout, on the Hub and the
  Workload Cluster
- Gitea: an in-cluster git remote for the fast edit-push-sync loop (see
  [below](#quick-sync-experiments-with-the-in-cluster-gitea))

**Trials** on the hub:

- Kargo promotion: one pipeline of whole clusters, the Hub first, then a second cluster through its Gate (see [`docs/kargo-promotion.md`](./docs/kargo-promotion.md))
- Velero file-system backups to an in-cluster SeaweedFS store (see
  [`apps/infra/velero/README.md`](./apps/infra/velero/README.md))
- Tetragon runtime security in the `orders` namespace, kind-helm only (see
  [`apps/infra/tetragon/README.md`](./apps/infra/tetragon/README.md))
- Kyverno admission policies on the helm flavors, guarding the `orders`
  namespace (`apps/infra/kyverno-policies`)

Charts and overlays for more components (Loki, crossplane,
kro, OCM/Submariner, Vault, …) live in [`apps/infra`](./apps/infra);
they come back to the hub with a claimed Ticket in [`docs/backlog`](./docs/backlog).

Beyond deployments, we feature:

- `mise` aiming at a more uniform environment locally and in CI
- `make` based tasks
- Github Actions: OpenTofu fmt/lint, Gatekeeper and Prometheus rule unit
  tests, the Kyverno policies against the rendered manifests, the Shared
  Component pins against flux-conductr's (`make shared-pins`), and the Sync Rehearsal (`make rehearsal`), which renders what
  each env deploys and applies it to a throwaway API server the way Argo CD
  would sync it
- An OLM flavor (`kind-olm`), originally the stand-in for OpenShift

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!--
### Built With

* [![Docker][Docker]][Docker-url]
* [![Terraform][Terraform]][Terraform-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

-->

<!-- GETTING STARTED -->

## Getting Started

### Prerequisites

- `make`, `docker`, `kubectl` and `go` (`make test`, `make lint`, `make rehearsal`)
- [`mise`](https://mise.jdx.dev): `mise install` puts every other tool at
  the version `.tool-versions` pins (OpenTofu, helm, kustomize, yq, jq,
  the Kyverno and Gatekeeper CLIs, promtool, the Sync Rehearsal's API
  server, …)
- `vcluster`, only for the experimental `make vind-up`

### Usage

#### Bring up the local Hub

1. Install the [prerequisites](#prerequisites), then the pinned tools:
   `mise install`.
2. Run `make cluster-up`. OpenTofu creates the single-node kind cluster
   `argocd-conductr-helm` (kubectl context `kind-argocd-conductr-helm`),
   installs Cilium and Argo CD and applies the root app. Argo CD then
   deploys everything else from git, Gitea included, and `cluster-up`
   pushes your current branch to that Gitea and points the Hub at it. It
   ends by printing the Argo CD URL, `Argo CD: http://localhost:<port>`
   (a free port, kept per checkout).
3. Log in to Argo CD as `admin`; `make argocd-initial-admin-password` shows
   the password.
4. Wait until every app is Synced and Healthy: about 10 minutes from
   scratch, most of it image pulls. Then `make test` checks the Baseline.
5. `make cluster-down` removes the cluster again.

Your edits reach the Hub through its in-cluster Gitea (`make gitea-push`),
so you need no GitHub repo of your own.

The root [`Makefile`](./Makefile) is the front door; run `make` for every
target. The usual loop, from nothing to a checked Hub and back:

```sh
make cluster-up     # the Hub (helm flavor), reading its in-cluster Gitea
make test           # the Baseline check (see CONTEXT.md)
# edit, commit, then:
make gitea-push     # Argo CD syncs the change within seconds
make cluster-down   # tear the Hub down again
```

[`docs/workflow.md`](./docs/workflow.md) describes each loop: what it acts
on, what it needs, when it is done, and the other clusters (kind-olm, the
Workload Cluster, vind).

If using github, you may want to disable github actions and/or add a public deployment key.

```
gh repo deploy-key add ...
```

### Secrets

Our preferred approach to secrets is sealed-secrets (have a look at [`gen-keys.sh`](./tools/gen-keys.sh) in case you'd like to use `sops` instead).

The Hub needs no key and no secret from outside git: the CA behind cert-manager's `cluster` ClusterIssuer and Velero's S3 credentials are made in the cluster, and the sealed-secrets controller makes its own key. To keep SealedSecrets of your own across rebuilds, put your key, a `kube-system` Secret, at `secret-sealed-secrets.yaml` in the repo root (gitignored): `make cluster-up` applies it when it exists. `assets/kubeseal.pem` is the maintainer's certificate; on a fork, replace it with yours.

We want lifecycle of things (Create/Destroy) to be as fast as possible, and pulling images is a big part of a cold start: a fresh hub pulls about 40 images from the internet (roughly 2.5 minutes of pulls, Grafana, Cilium and Argo CD being the largest). No cluster uses an image cache by default, because a cache is a property of your machine, not of this repo.

If your machine runs pull-through registry caches (one `registry:2` per upstream registry, attached to the `kind` Docker network), point the kind nodes at them in your local, gitignored `tf/terraform.tfvars` with `containerd_config_patches`. [`tf/sample.tfvars`](./tf/sample.tfvars) has a commented example for `docker.io`, `quay.io`, `registry.k8s.io` and `ghcr.io`; no checked-in var-file sets any. The example uses containerd's legacy `registry.mirrors` syntax, which the containerd 2.3 of the current kind node image still accepts. Changing the patches recreates the cluster on its next apply, and images from other registries (Kyverno's `reg.kyverno.io`, for one) are still pulled directly. Further ideas
for faster cold starts are in [`docs/TODO.md`](./docs/TODO.md).

### Quick sync experiments with the in-cluster Gitea

Every hub flavor (`kind-helm`, `kind-olm`, `vind-helm`) deploys a bare, single-pod
[Gitea](https://about.gitea.com) ([`apps/infra/gitea`](./apps/infra/gitea)) to
act as an in-cluster git remote for quick Argo CD sync experiments — edit,
push, sync without leaving the cluster or waiting on GitHub.

Admin credentials are the chart defaults — `gitea_admin` / `r8sA8CPHD9!bt6d` —
a local throwaway, fine for `kind`. Reach the UI/API from the host through a
port-forward on a free local port (other copies of this repo, in other
accounts too, may run on the same machine, so none is fixed):

```sh
port=$(tools/host-port --free)
kubectl -n gitea port-forward svc/gitea-http "$port:3000"
```

To try Argo CD against a repo of your own on this Gitea, run
[`tools/gitea-sync-demo.sh`](./tools/gitea-sync-demo.sh): it creates a repo,
pushes manifests, points a throwaway `Application` at it and verifies initial
sync, update, prune and self-heal before cleaning up after itself. The script
is deliberately imperative — everything it touches is ephemeral demo state
that is removed on exit, so the declarative rule ("edit manifests, commit, let
Argo CD sync") still holds for anything durable.

### Choosing the Hub's git server

The Hub reads its own config (root app, infra ApplicationSets, `orders`)
from the git server you pick when you create it:

```sh
make cluster-up                          # the Hub's in-cluster Gitea (the default): the Change loop in seconds
make cluster-up GIT_SERVER=github        # GitHub
make cluster-up GIT_SERVER=<repo URL>    # another server (push to it first, see below)
```

Every branch names `main` as the branch the Hub tracks
([ADR 0002](./docs/adr/0002-one-branch-one-pipeline.md)). With
`GIT_SERVER=github` the Hub reads GitHub's `main`, the last Release, not your
checkout: a commit reaches it only through `git push origin main`.

With Gitea, a commit reaches the Hub within seconds of `make gitea-push`,
without a GitHub round trip. Argo CD deploys Gitea itself, so the Hub still
boots from GitHub; `cluster-up` then waits for Gitea, pushes the current
branch to it and points the root app at it (`make gitea-hub` does the same for
a running Hub). `make cluster-olm-up` does the same for kind-olm, on its own
Gitea; point the Gitea targets and `gitops-switch` below at it with
`HUB_CLUSTER=argocd-conductr`. After that:

```sh
# edit, commit, then instead of git push:
make gitea-push
make gitops-switch TO=github    # back to GitHub (TO=gitea to return)
```

`make gitea-push` first runs the Sync Rehearsal of the committed HEAD and
refuses to push when it fails (`REHEARSAL=skip` overrides). It then pushes the current branch as the branch the Hub tracks
(`main`, named in `envs/`), through a temporary clone in which every repo URL
under `envs/` points at Gitea, so that rewrite only ever exists on Gitea: your
checkout and GitHub keep the GitHub URL. On first use it creates the repo, a
push hook that tells Argo CD about each push, and the Gates the Envs read
(`stage/cluster-prod`) when missing, at the commit it just pushed; nothing
comes from GitHub. Gitea's repos live on the cluster, so **a rebuild resets
promotion state**: Gitea starts empty, the Gate starts again at the new
`main`, and the Workload Cluster then runs that commit.

`make cluster-workload-up` takes the same `GIT_SERVER`, and reads only its
Gate there. On GitHub it refuses while the Gate is missing and prints the
push that creates it. On Gitea, the workload cluster reads the Hub's Gitea at
`http://argocd-conductr-helm-control-plane:30300/…`, the Hub node's name,
which every container and pod on the `kind` network resolves. Argo CD and
Kargo on both clusters use that one URL.

For another server, push first with `make gitops-push PUSH_URL=… REPO_URL=…`
(the URLs rewritten to `REPO_URL`, what Argo CD reads), then
`make cluster-up GIT_SERVER=<REPO_URL>`, or `make gitops-switch TO=<REPO_URL>`
for a running Hub.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Plans

Tracked work items, the Tickets, live in [`docs/backlog/`](./docs/backlog/) as
plain files. `backlog board` ([Backlog.md](https://github.com/MrLesk/Backlog.md))
shows them. The Plans they belong to are in [`docs/plans/`](./docs/plans/), one
folder per area. A few older loose ends are in [`docs/TODO.md`](./docs/TODO.md).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Known Issues

- [Alert only if certain time passed](https://github.com/argoproj/notifications-engine/issues/99)
- [Wildcards in Argo CD sourceNamespaces prevent resource creation](https://github.com/argoproj-labs/argocd-operator/issues/849)
- `argcocd` cli does not support apps with multiple sources.
- [Support configuration of HTTP_PROXY, HTTPS_PROXY and NO_PROXY for Gateway DaemonSet](https://github.com/submariner-io/submariner/issues/3007)
- Appears there is not straight forward way to make OLM Deployments use one pod per Deployment/Replica
- [Create a dry run tool for ConfigurationPolicy](https://issues.redhat.com/browse/ACM-14161)
- [RFE Create tools to assist in Policy development](https://issues.redhat.com/browse/ACM-4697)
- [Operator cannot be upgraded with the error "Cannot update: CatalogSource was removed" while the CatalogSource exists in OpenShift 4](https://access.redhat.com/solutions/6603001)

## References

- [OLMv1 Design Decisions](https://github.com/operator-framework/operator-controller/blob/main/docs/project/olmv1_design_decisions.md)
- [Kustomized Helm (Application plugin)](https://medium.com/dzerolabs/turbocharge-argocd-with-app-of-apps-pattern-and-kustomized-helm-ea4993190e7c)
- [Bootstrapping: ApplicationSets vs App-of-apps vs Kustomize](https://github.com/argoproj/argo-cd/discussions/11892)
- [Argo CD 2.10: ApplicationSet full templating](https://medium.com/@geoffrey.muselli/argocd-2-10-applicationset-full-templating-b94ce90fde96)
- [viaduct-ai/kustomize-sops](https://github.com/viaduct-ai/kustomize-sops)
- [Introduction to GitOps with Argo CD](https://blog.codecentric.de/gitops-argocd)
- [3 patterns for deploying Helm charts with Argo CD](https://developers.redhat.com/articles/2023/05/25/3-patterns-deploying-helm-charts-argocd?sc_cid=7013a0000034Yq3AAE)
- [Self Managed Argo CD — App Of Everything](https://medium.com/devopsturkiye/self-managed-argo-cd-app-of-everything-a226eb100cf0)
- [Setting up Argo CD with Helm](https://www.arthurkoziel.com/setting-up-argocd-with-helm/)
- [terraform-argocd-bootstrap](https://github.com/iits-consulting/terraform-argocd-bootstrap)
- [Argo CD with Kustomize and KSOPS using Age encryption](https://vikaspogu.dev/blog/argo-operator-ksops-age/)
- <https://blog.devgenius.io/argocd-with-kustomize-and-ksops-2d43472e9d3b>
- <https://github.com/majinghe/argocd-sops>
- <https://dev.to/callepuzzle/secrets-in-argocd-with-sops-fc9>
- [Argo CD Application Dependencies](https://codefresh.io/blog/argo-cd-application-dependencies/)
- [Progressive Syncs (alpha)](https://argo-cd.readthedocs.io/en/stable/operator-manual/applicationset/Progressive-Syncs/)
- [Custom Root CAs in OpenShift](https://kenmoini.com/post/2022/02/custom-root-ca-in-openshift/)
- [Finding: vind (vCluster in Docker) as a kind replacement](./docs/finding-vind-evaluation.md) — why we stay on `kind` for now

<!-- CONTRIBUTING -->

## Contributing

Contributions are what make the open source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

<p align="right">(<a href="#readme-top">back to top</a>)</p>
<!--
### Top contributors:

<a href="https://github.com/deas/argocd-conductr/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=deas/argocd-conductor" alt="contrib.rocks image" />
</a>
-->

<!-- LICENSE -->

## License

Distributed under the MIT License. See [`LICENSE`](./LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->
<!--
## Contact

Your Name - [@twitter_handle](https://twitter.com/twitter_handle) - email@email_client.com

Project Link: [https://github.com/deas/argocd-conductr](https://github.com/deas/argocd-conductr)

<p align="right">(<a href="#readme-top">back to top</a>)</p>
-->

<!-- ACKNOWLEDGMENTS -->
<!--
## Acknowledgments

* []()
-->

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
