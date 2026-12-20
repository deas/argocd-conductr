# 07 — OCM off the Hub

Status: claimed @claude
Blocked by: none

**What to build:** the Hub (and vind-helm, which mirrors it) runs no OCM:
no `registration-operator-hub`, `submariner-operator`,
`submariner-k8s-broker` or `csr-approver`. kind-olm keeps OCM's empty state.

Asked for by a human on 2026-12-21 ("Can we just remove ocm from the hub?",
scope "Hub + vind-helm").

- [ ] The four apps are gone from the `kind-helm` and `vind-helm` appsets.
- [ ] `tools/validate.sh` passes for kind-helm, kind-olm and vind-helm.
- [ ] On the Hub, Argo CD pruned them; every app Synced/Healthy, the Baseline passes.
