# 06 — Recent versions for OCM's empty state

Status: done
Blocked by: none

**What to build:** the components 04 brought back run their newest upstream
releases, still Synced/Healthy on the Hub and kind-olm.

Asked for by a human on 2026-12-20 ("Ensure OCM and other components we just
brought back are on recent versions.").

- [x] `registration-operator-hub` vendors OCM's `cluster-manager` chart 1.4.0
      (was 0.15.1), still without a `ClusterManager`.
- [x] `submariner-operator` vendors chart 0.25.0 (was 0.18.1) with the local
      post-install job, and the Submariner it creates runs 0.25.0.
- [x] `submariner-k8s-broker` is pinned to 0.25.0 (was 0.18.1) in every env.
- [x] csr-approver and kind-olm's cluster-manager Subscription are checked.
- [x] `tools/validate.sh` passes for kind-helm, kind-olm and vind-helm.
- [x] Every app is Synced/Healthy on kind-olm and the Hub; the Baseline passes.

## Comments

- 2026-12-21, @claude: cluster-manager chart 0.15.1 -> 1.4.0 (vendored
  verbatim minus `crds/`; the empty state is now `clusterManager.create:
  false`), submariner operator and broker 0.18.1 -> 0.25.0. Already newest:
  csr-approver (`wip` of deas/csr-approver, last change 2024-11, image
  `latest`) and kind-olm's cluster-manager Subscription (v1.3.1 is the top of
  the operatorhubio `stable` channel, so kind-olm's two operators now differ:
  v1.3.1 and v1.4.0, see 05).
- The upgrade broke the submariner post-install job, which had only ever
  created the Submariner: its Role lacked `patch`, and a failed Job was never
  rerun (now `before-hook-creation`). Its log also printed the broker token
  (`set -x`, `tee`, client-side apply's error echoing the patch); it no longer
  does. Upgraded to 0.25.0, the 0.18.1 gateway and route agent crashlooped
  (`await-node-ready.sh` missing) until the job updated the Submariner.
- Live: kind-olm 24/24 apps Synced/Healthy, all Submariner pods on 0.25.0;
  Hub 25/25, Baseline passed. vind-helm checked statically only.
