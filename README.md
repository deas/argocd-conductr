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

The primary goal of this project is to exercise with Argo CD based [GitOps](https://gitops.tech) deployment covering the full cycle - up to production via promotion, if you want to. Experimentation and production should not conflict.

The change process starts at localhost. Hence, we consider `kind` experience very important. Given that, some elements may be useful in CI context. Most things, should play nice productive environments as well.

The project started out using `kind` for fast iteration against OpenShift in production. OpenShift is less of a primary target these days: full cluster rebuild cycles there are/were too slow. `kind` (the Hub) is where things get built and verified; the OpenShift-specific bits (`openshift-*` namespaces, the OLM flavor, the [`openshift`](./docs/plans/openshift) Plan) stay, but no longer drive decisions.

<!-- https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/organizing-information-with-collapsed-sections -->
<details>
<summary>Demo using opentofu bootstrapping a single node kind cluster showing deployments,statefulsets and daemonsets as they enter their desired state 🪄🎩🐰
</summary>

![Demo](./assets/demo.gif)

</details>

### Goals

- Speed : A fast cycle from localhost to production 🚀
- Fail early and loud (notifications)
- Scalability
- Simplicity (yes, really)
- Composability
- Target `kind` first, and vanilla `Kubernetes`; Openshift (including `crc`) is secondary

### Non Goals

### Decisions

Stage propagation is hard. Folders, branches, repos, ... you name it. All those come with pros and cons and it ends up being a tradeoff. Apparently, it is so hard that a dedicated project [kargo](https://kargo.io) was born to solve it. Long story short:

We started out mapping stages to folders (`envs/<env>`) on a single long lived branch. That no longer holds: an env now names a cluster class and bootstrap flavor, never a stage, and [kargo](https://kargo.io) moves changes between stages. We follow [effective processes for monorepos](https://github.com/akuity/kargo/discussions/3203#discussioncomment-11718663): humans still edit a single long lived branch, stage overlays live in `apps/apps/<app>/stages/<stage>`, and Kargo writes promotion output to machine-owned branches only — per-app Rendered Configs on `rendered` (stages `test` → `prod`) and whole-env promotion to a second cluster on `stage/cluster-*`. It runs on the hub as an experiment. History, decision and direction: [ADR 0001](./docs/adr/0001-stage-propagation.md); mechanics: [`docs/kargo-promotion.md`](./docs/kargo-promotion.md).

We use single level environment staging with one cluster per environment (the per-app `orders` stages, two namespaces on the hub, are the one exception — see the ADR). We do not use names and namespaces in this context, and we don't even dare to do multi-tenancy in a single cluster (OLMv1 drops it). This should help with isolation, loose coupling, support the cattle model and keep things simpler. We want cluster scoped staging. Using another nested level introduces issues ("Matrjoschka Architecture").

We prefer Pull over Push.

We focus on one "Platform Team" managing many clusters using a single repo. It should enable ArgoCD embedding for Application verticals.

Following the App of Apps pattern, each env has a root `Application` (`envs/<env>/app-root.yaml`; the default hub uses [`envs/kind-helm`](./envs/kind-helm), the OLM flavor [`envs/kind-olm`](./envs/kind-olm)). The root app kicks off various `ApplicationSets` covering similarly shaped (e.g. `helm`/`kustomize`) apps hosted in [`apps`](./apps). Within that folder, we do not want Argo CD resources. This helps with separation and quick testing cycles.

OLM footprint has a bigger footprint than helm and it comes with its own set of issues as well. It is higher level and way more user friendly. With some components (e.g. Argo CD, Loki, LVM) `helm` is the second class citizen. With others (e.g. Rook), it's the opposite. We prefer first class citizens. Hence, the `kind-olm` flavor brings in OLM when it is not there initially (such as on `kind`). The default hub cluster (`make cluster-up`) runs the olm-less `kind-helm` flavor, which replaces the OLM-provided operators with helm charts.

### Features

The hub's **Core Components** (see [`CONTEXT.md`](./CONTEXT.md)) — everything a
fresh `make cluster-up` brings up Synced and Healthy:

- Argo CD (self managed) with Notifications
- Cilium (without kube-proxy)
- Envoy Gateway: the `hub` Gateway, with an HTTPRoute to Argo CD
  (LoadBalancer IP from
  [cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind),
  which `make cluster-up` starts on the host)
- cert-manager
- Sealed Secrets (SOPS is supported too)
- Gatekeeper with the gatekeeper-library
- kube-prometheus-stack, grafana-operator and metrics-server
- reflector
- Argo Rollouts: `orders` runs as a canary Rollout in stage `test`
- Gitea: an in-cluster git remote for the fast edit-push-sync loop (see
  [below](#quick-sync-experiments-with-the-in-cluster-gitea))

**Experiments** on the hub:

- Kargo promotion pipelines — per-app Rendered Configs and whole-env
  promotion to a second cluster (see [`docs/kargo-promotion.md`](./docs/kargo-promotion.md))

Charts and overlays for more components (Loki, crossplane,
kro, OCM/Submariner, Velero, Vault, …) live in [`apps/infra`](./apps/infra);
they come back to the hub with a claimed Ticket in [`docs/plans`](./docs/plans).

Beyond deployments, we feature:

- `mise` aiming at a more uniform environment locally and in CI
- `make` based tasks
- Github Actions: OpenTofu fmt/lint, Gatekeeper and Prometheus rule unit
  tests, and [`tools/validate.sh`](./tools/validate.sh), which renders what
  each env deploys and validates it with kubeconform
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

Some opinions first:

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

### Prerequisites

- `make`
- `kubectl`
- `mise` (highly recommended)
- `docker` (if using `kind`)
- `opentofu` (required to bring up a cluster)
- `vcluster` (only for the experimental `make vind-up`)
- `helm` (for `tools/validate.sh` and `make test-prom-rules`)
- `go` (for `make test` and `make lint`)

### Usage

For basic demo purposes, you can use this public repo. If you want to run against your own, replace the git server reference with your own.

The root [`Makefile`](./Makefile) is the entrypoint. Run `make` for the full
list of targets; the **Clusters** section brings everything up from scratch
(`kind` cluster → cilium → Argo CD → root app) via the OpenTofu module in
[`./tf`](./tf), which it drives for you:

```sh
make cluster-up            # default hub cluster (helm flavor, reads its in-cluster Gitea) - the usual entrypoint
make cluster-workload-up   # optional second "workload" cluster (pull model)
make cluster-olm-up        # optional: the OLM flavor (kind-olm), on its own Gitea
make kargo-connect         # wire the workload Kargo shard back to the hub
make cluster-down          # tear the hub back down (CLUSTER=olm or CLUSTER=workload for the others)
```

`make test` is the Hub's **Baseline** check (see [`CONTEXT.md`](./CONTEXT.md)):
run it right after `make cluster-up`, against whatever cluster your kubeconfig
points at. It waits up to 20 minutes (`BASELINE_SETTLE_TIMEOUT=30m make test`
to change that) for every Argo CD Application to be Synced and Healthy with no
alert firing except `Watchdog`, and passes as soon as that holds. A failure
names each offending Application and alert, plus stuck pods as evidence. It
only reads the cluster. Its pure parts run without one:
`go test ./test -ginkgo.label-filter=unit`. The Baseline is the Hub's: on
kind-olm it fails only its Argo CD server check, which expects the helm
release's name.

Experimental: `make vind-up` brings up the same helm-flavor cluster on
[vind](https://github.com/loft-sh/vind) (vCluster in Docker) instead of `kind` —
the `vcluster` CLI creates the cluster and the OpenTofu module consumes it in
external-cluster mode. See [`docs/vind.md`](./docs/vind.md).

`cluster-up` picks the right `tofu` workspace and tfvars per cluster, and
selects that workspace only while it runs (`tools/in-tofu-workspace`), so you
never touch `tofu workspace` directly. It publishes the Argo CD server on a
host port picked once per checkout (other copies of this repo may share the
machine, so none is fixed) and prints its URL; if something else holds that
port, `make -C tf repick-argocd-port` picks another. The OLM-preferring
`kind-olm` flavor comes up with `make cluster-olm-up` (cluster
`argocd-conductr`, tofu workspace `olm`, `terraform-batman.tfvars`)
(see [`tf/`](./tf) for the underlying `apply`/`quick-destroy` engine, and
[`docs/kargo-promotion.md`](./docs/kargo-promotion.md) for the two-cluster
promotion flow).

If using github, you may want to disable github actions and/or add a public deployment key.

```
gh repo deploy-key add ...
```

If you want to see what a target will do before running it, dry-run it first:

```
make -n cluster-up
```

Beware: `make -n` still runs every recipe line that calls `$(MAKE)`, so the
`cluster-*` targets still create their tofu workspace if it is missing (and
select it back afterwards); the nested `make -C tf apply` only prints. Run it without `-n` once you feel confident
to get the ball rolling.

### Secrets

Our preferred approach to secrets is sealed-secrets (have a look at [`gen-keys.sh`](./tools/gen-keys.sh) in case you'd like to use `sops` instead).

The hub needs one out-of-git input: the sealed-secrets key, a `kube-system` Secret at `secret-sealed-secrets.yaml` in the repo root (gitignored). `make cluster-up` refuses to start without it. The [SealedSecrets](./apps/infra/private/) in git are sealed for that key (`assets/kubeseal.pem`), and we won't be sharing it: on a fork, generate your own key pair, replace `assets/kubeseal.pem` and reseal them.

We want lifecycle of things (Create/Destroy) to be as fast as possible, and pulling images is a big part of a cold start: a fresh hub pulls about 40 images from the internet (roughly 2.5 minutes of pulls, Grafana, Cilium and Argo CD being the largest). No cluster uses an image cache by default, because a cache is a property of your machine, not of this repo.

If your machine runs pull-through registry caches (one `registry:2` per upstream registry, attached to the `kind` Docker network), point the kind nodes at them in your local, gitignored `tf/terraform.tfvars` with `containerd_config_patches`. [`tf/sample.tfvars`](./tf/sample.tfvars) has a commented example for `docker.io`, `quay.io`, `registry.k8s.io` and `ghcr.io`; no checked-in var-file sets any. Two caveats: the example uses containerd's legacy `registry.mirrors` syntax, which is not yet verified on the containerd 2.x of current kind node images, and changing the patches recreates the cluster on its next apply. Further ideas
for faster cold starts are in the Backlog, [`docs/TODO.md`](./docs/TODO.md).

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

Create a repo (make it public and Argo CD needs no repo credentials) and push:

```sh
curl -su 'gitea_admin:r8sA8CPHD9!bt6d' -X POST "localhost:$port/api/v1/user/repos" \
  -H 'Content-Type: application/json' -d '{"name": "sync-lab", "auto_init": true}'
git clone "http://gitea_admin:r8sA8CPHD9%21bt6d@localhost:$port/gitea_admin/sync-lab.git"
```

From inside the cluster — i.e. as an `Application` `repoURL` — the same repo is

```
http://gitea-http.gitea.svc.cluster.local:3000/gitea_admin/sync-lab.git
```

Repositories and the sqlite database live on a small PVC, so they survive pod
restarts — but they are pruned together with the gitea app itself.

For a scripted end-to-end pass of exactly this loop, run
[`tools/gitea-sync-demo.sh`](./tools/gitea-sync-demo.sh): it creates a repo,
pushes manifests, points a throwaway `Application` at it and verifies initial
sync, update, prune and self-heal before cleaning up after itself. The script
is deliberately imperative — everything it touches is ephemeral demo state
that is removed on exit, so the declarative rule ("edit manifests, commit, let
Argo CD sync") still holds for anything durable.

### Choosing the Hub's git server

The Hub reads its own config (root app, infra ApplicationSets,
`rendered-apps`) from the git server you pick when you create it:

```sh
make cluster-up                          # the Hub's in-cluster Gitea (the default): the fast loop
make cluster-up GIT_SERVER=github        # GitHub
make cluster-up GIT_SERVER=<repo URL>    # another server (push to it first, see below)
```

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

`make gitea-push` pushes the current branch as the branch the Hub tracks
(`wip`, named in `envs/`), through a temporary clone in which every repo URL
under `envs/` points at Gitea, so that rewrite only ever exists on Gitea: your
checkout and GitHub keep the GitHub URL. On first use it creates the repo, a
push hook that tells Argo CD about each push, and Gitea's `rendered` and
`stage/*` branches (seeded from GitHub). Gitea's repos live on the cluster, so
a rebuild starts it empty, and Kargo's branches start again from GitHub's
copies: the Workload Cluster then runs what GitHub's `stage/cluster-prod`
holds until the next promotion (promotion-gitops 07).

`make cluster-workload-up` takes the same `GIT_SERVER`: on Gitea, the
workload cluster reads the Hub's Gitea at
`http://argocd-conductr-helm-control-plane:30300/…`, the Hub node's name,
which every container and pod on the `kind` network resolves. Argo CD and
Kargo on both clusters use that one URL.

For another server, push first with `make gitops-push PUSH_URL=… REPO_URL=…`
(the URLs rewritten to `REPO_URL`, what Argo CD reads), then
`make cluster-up GIT_SERVER=<REPO_URL>`, or `make gitops-switch TO=<REPO_URL>`
for a running Hub.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Plans

Tracked work items live in [`docs/plans/`](./docs/plans/), one folder per area.
Loose ends that are not Tickets yet, and the Tickets waiting on a human, are
in the Backlog, [`docs/TODO.md`](./docs/TODO.md).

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
