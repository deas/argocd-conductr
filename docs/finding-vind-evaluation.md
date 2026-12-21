# Finding: vind (vCluster in Docker) as a kind replacement

**Date:** 2026-07-13
**Context:** Local dev substrate for this repo (currently `kind` via the
`tehcyx/kind` Terraform provider)
**Verdict:** Right shape, wrong time — keep `kind`; revisit vind later.

> **Update (2026-07-17):** the time-boxed spike this finding recommends has
> landed as `make vind-up` — see [vind.md](./vind.md). It runs *alongside*
> kind (does not touch the kind provisioning spine): the `vcluster` CLI creates
> the Docker cluster and OpenTofu consumes it in external-cluster mode, which
> sidesteps friction #1 (no vind TF provider). It stays on vind's default
> flannel CNI rather than re-solving Cilium-on-vind (friction #2), so the root
> env is `envs/vind-helm` = `kind-helm` minus cilium.

> **Update (2026-12-21):** researched again for speed, fit with this repo and
> maturity — see [Revisit 2026-12-21](#revisit-2026-12-21). The verdict holds
> for the Hub; the image cache gives vind a concrete speed case as a fast
> rebuild loop next to kind. Nothing below was timed on this machine.

## What vind is (and is not)

- **vind** = vCluster's **Docker driver**: a *standalone, real* Kubernetes
  control plane (with its own kubelet[s]) in Docker containers. It is a
  kind-shaped tool and is the only sensible comparison to our setup.
- It is **not** classic vcluster. Classic vcluster is a *virtual* control plane
  running as pods **inside a host cluster** with no nodes of its own; workloads
  sync down to the host and run on the host's kubelet/CNI/network. That model
  virtualizes the *app* layer, but this repo's product *is* the *platform* layer
  (CNI, operators, admission control, cross-cluster networking), so classic
  vcluster is structurally unsuitable and is out of scope for this finding.

## Why vind is capable (fits our needs)

Unlike classic vcluster, vind runs a real control plane, so the things we test
survive:

- **Real, swappable CNI.** We disable the default CNI and run **Cilium** with
  `kubeProxyReplacement` (`tf/main.tf`, `helm_release.cilium`). vind supports
  disabling its default (Flannel + kube-proxy) and installing Cilium — Loft
  publishes an official Cilium-on-vind guide.
- **Real nodes.** submariner gateways (`submariner.io/gateway` node label) and
  two-cluster kargo promotion need real per-node identity and networking; vind
  has it, classic vcluster does not.
- **LoadBalancer out of the box** (auto HAProxy) — overlaps with our
  cloud-provider-kind preference (see `tf/README.md`).
- **Shared Docker image cache** (no `kind load` round-trips),
  **pause/resume/sleep**, **snapshots**, and **multi-node** via
  `experimental.docker.nodes`.

## Why we are not switching now (three concrete frictions)

1. **No drop-in Terraform provider.** Our provisioning *is* the `tehcyx/kind`
   provider: the `kind_cluster` resource drives `disable_default_cni`,
   `extra_mounts`, `extra_port_mappings`, `containerd_config_patches`,
   `kubeadm_config_patches`, `feature_gates`, node labels and subnets
   (`tf/main.tf`, `tf/providers.tf`), and the k8s/helm/kubectl providers derive
   their connection *from that resource*. The `loft-sh/loft` Terraform provider
   manages *virtual clusters on a Loft platform*, **not** standalone vind. There
   is a `setup-vind` GitHub Action and a CLI + `vcluster.yaml`, but adopting vind
   means **rewriting the provisioning spine**, not flipping a provider.
2. **Cilium-on-vind is explicitly experimental** (config under
   `experimental.docker.nodes`) with a sharp gotcha: with kube-proxy disabled,
   `k8sServiceHost` must be the API server's **literal IP** or Cilium hangs at
   `Init:0/6`. We would be re-solving CNI bring-up we already have working and
   pinned.
3. **Maturity delta.** `kind` is a k8s-SIG project our entire flow — and our
   accumulated finding docs — is hardened against. vind was announced in
   early 2026 (see [Maturity](#maturity)).
   Swapping the substrate is riskiest exactly when the stack (submariner, OLM,
   two-cluster kargo) is most integration-sensitive.

## Recommendation

- **Stay on `kind`** for the platform/provisioning layer.
- vind is worth a **time-boxed spike** for fast app inner-loop work (image
  cache + built-in LoadBalancer + sleep/wake) *alongside* kind — not a
  migration.
- **Revisit** if vind ships a first-class Terraform provider **and**
  Cilium + kube-proxy-replacement graduates out of `experimental`.

## Revisit 2026-12-21

### Speed

Creating an empty cluster is not where the time goes; image pulls and the
Argo CD sync are (a fresh Hub pulls about 40 images, roughly 2.5 minutes —
README).

1. **Image cache — the biggest lever.** vind's registry proxy is on by
   default and shares the host Docker daemon's containerd image store with
   the cluster, so images the host already has are not downloaded again
   (Loft reports ~45 ms for a locally built image, no `kind load`). A
   rebuilt vind cluster could skip most pulls, which is the Backlog item
   "rebuild a cluster from cached images" (`docs/TODO.md`) without one
   `registry:2` per upstream.
   - Needs Docker's containerd image store: this machine has it (Docker
     29.10.1, `driver-type io.containerd.snapshotter.v1`).
   - **Confirmed 2026-12-21:** images pulled from the internet stay in the
     host store across cluster deletes (vind bind-mounts the host's
     containerd socket). Measured on this machine: the cold `vind-up` took
     1m33s to bootstrap and about 8 minutes until every app was
     Synced/Healthy. After `vind-down`, the next `vind-up` took 54 s to
     bootstrap and 2m57s to all 18 apps Synced/Healthy; image pulls took
     about 1 s each, 23 images were already present.
   - `:latest` tags default to `imagePullPolicy: Always` and skip the cache.
2. **Snapshot / restore** (Docker driver, vCluster ≥ 0.34): snapshot a
   synced cluster to a local file or OCI, then
   `vcluster create --restore` to skip most of the sync. Limits: no
   persistent-volume data (the in-cluster Gitea repo, Prometheus and
   Grafana data are lost), no cluster certificates, an in-place restore does
   not reapply the saved config, and old state can bring back stale CRDs
   (the deadlock vind already hit once on kube-prometheus-stack).
3. **Sleep / wake** (`vcluster pause` / `resume`, under 3 s, pods restart).
   kind gets close with `docker stop` / `start` on the node: a small gain.
4. **Cluster creation and in-place Kubernetes upgrades.** Loft claims
   30–60 s vs 60–120 s for kind (vendor figure). In-place upgrades avoid a
   full rebuild on a Kubernetes version bump.

A fair comparison also needs kind with a working registry cache: the
`tf/sample.tfvars` example is still unverified on containerd 2.x.

### Fit with this repo

Already fits: `make vind-up` works (vcluster CLI creates, OpenTofu installs
in external-cluster mode), `envs/vind-helm` is kept in step with the Hub and
passes `tools/validate.sh`, and both are single-node.

| Gap | Effect |
|---|---|
| No OpenTofu provider for vind | The cluster comes from the `vcluster` CLI; kind's knobs (`extra_port_mappings`, containerd and kubeadm patches) do nothing there. |
| Flannel instead of Cilium | `vind-helm` is the Hub minus Cilium; Cilium on vind is still experimental (`k8sServiceHost` must be the API server's literal IP without kube-proxy). |
| No Gateway | `envoy-gateway`, `gateway-api` and the Argo CD HTTPRoute were dropped for lack of LoadBalancer IPs, but vind ships a LoadBalancer (HAProxy, no `sudo` needed on Linux). Probably closable — untested. |
| Gitea tooling is kind-only | `tools/gitea` builds `$cluster-control-plane:30300` URLs and `vind-up` is not wired to `GIT_SERVER`; vind reads GitHub and misses the Gitea fast loop. |
| No Kargo, no Baseline | Reflector stays on `wip`, no `stage/cluster-*` gating, `make test` is Hub-only; a vind workload cluster would need networking across Docker networks to the Hub. |
| Host requirement | Flannel needs `br_netfilter`, not loaded at boot here (Cilium avoids it). |
| Persistent store | Old state carries across runs (the stale-CRD deadlock); fresh kind nodes avoid that. |

### Maturity

From GitHub's public API on 2026-12-21:

- **vCluster** (`loft-sh/vcluster`, where vind's code lives in
  `pkg/cli/*_docker.go`): mature and very active. Started April 2021, about
  11.5k stars, ~200 contributors, Apache-2.0. At least 100 commits since
  2026-09-21; 19 stable releases since September with several lines
  maintained at once (v0.38.1 and v0.37.9 on 2026-12-16, backports to
  v0.34–v0.36), a v0.39 alpha out. Single-vendor (Loft Labs), not a CNCF
  or SIG project like kind, still 0.x with occasional breaking changes.
- **vind** (the Docker driver): young and lightly maintained. The
  `loft-sh/vind` repo is docs only (created 2026-01-17, last push
  2026-06-04, ~1k stars). The driver code gets steady small fixes in the
  vCluster repo: credential files written owner-only (2026-11-30, after a
  world-readable kubeconfig/token report), patched default Kubernetes images
  and image-tag fixes backported to v0.34–v0.36 (September/October), Podman
  support (September). Open driver bugs and PRs are mostly arm64/macOS.
  Multi-node and Cilium stay under `experimental.docker.*`.

Low risk of it disappearing, real risk of rough edges: fine for the optional
fast-rebuild experiment, not something to rebuild the Hub on. If vind gets
used more, pin the `vcluster` CLI in `.tool-versions` (local is v0.38.0,
v0.38.1 is out; it is not managed by `mise` today).

### Next steps (all touch clusters — a human runs them)

1. Time `vind-up` / `vind-down` / `vind-up` against `make cluster-up`.
2. Bring the Gateway back on vind via its built-in LoadBalancer.
3. Teach `tools/gitea` about vind.
4. Snapshots later: the Gitea volume is not saved.

## Sources

- <https://github.com/loft-sh/vind> · vind vs kind:
  <https://github.com/loft-sh/vind/blob/main/docs/vind-vs-kind.md>
- Cilium on vind (Part 1):
  <https://www.vcluster.com/blog/cilium-powered-tenant-clusters-part-1-cilium-cni-vind>
- vind advanced features (sleep/wake, registry proxy, custom networking):
  <https://www.vcluster.com/blog/vind-advanced-features-sleep-wake-registry-proxy-custom-networking>
- `setup-vind` action: <https://github.com/loft-sh/setup-vind> · Loft Terraform
  provider: <https://registry.terraform.io/providers/loft-sh/loft/latest/docs>
- vCluster repo and releases: <https://github.com/loft-sh/vcluster>,
  <https://github.com/loft-sh/vcluster/releases>
- Snapshot limits (v0.36):
  <https://oneuptime.com/blog/post/2026-08-21-clone-restore-vcluster-oci-snapshot-reapply-config/view>
