# 06 — Recent versions for OCM's empty state

Status: claimed @claude
Blocked by: none

**What to build:** the components 04 brought back run their newest upstream
releases, still Synced/Healthy on the Hub and kind-olm.

Asked for by a human on 2026-12-20 ("Ensure OCM and other components we just
brought back are on recent versions.").

- [ ] `registration-operator-hub` vendors OCM's `cluster-manager` chart 1.4.0
      (was 0.15.1), still without a `ClusterManager`.
- [ ] `submariner-operator` vendors chart 0.25.0 (was 0.18.1) with the local
      post-install job, and the Submariner it creates runs 0.25.0.
- [ ] `submariner-k8s-broker` is pinned to 0.25.0 (was 0.18.1) in every env.
- [ ] csr-approver and kind-olm's cluster-manager Subscription are checked.
- [ ] `tools/validate.sh` passes for kind-helm, kind-olm and vind-helm.
- [ ] Every app is Synced/Healthy on kind-olm and the Hub; the Baseline passes.
