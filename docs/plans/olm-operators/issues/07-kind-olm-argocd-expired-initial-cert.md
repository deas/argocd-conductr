# 07 — kind-olm's ArgoCD CR carries an expired placeholder certificate

Status: done
Blocked by: none

**What to build:** kind-olm's Argo CD trusts no stale TLS certificate.

`spec.tls.initialCerts` in kind-olm's `ArgoCD` resource
(`apps/infra/argo-cd/envs/kind-olm`) maps a host named `foo` to a
kube-apiserver certificate from an old kind cluster, valid 2025-05-26 to
2026-05-26. It is expired, and no repo host is called `foo`, so it looks like
an example left in place. tofu reads the same file to bootstrap the
instance (module `argocd_olm`).

- [x] The `foo` entry is gone, or replaced by a certificate a repo host
      really uses.
- [x] `tools/validate.sh kind-olm` passes.
- [x] Live, if kind-olm is up: the `argo-cd` app is Synced/Healthy and
      `argocd-tls-certs-cm` has no `foo` entry.

## Comments

2026-12-20 — Done: removed `initialCerts` from the ArgoCD CR; `tls.ca: {}`
stays. Checked live on kind-olm: after a hard refresh the CR has no
`initialCerts`. The operator writes them only when it creates
`argocd-tls-certs-cm` and never removes them, so on this running cluster the
`foo` key was removed by hand. It stayed gone a minute later, and a fresh
kind-olm never gets it. `argo-cd` and every other app Synced/Healthy;
`tools/validate.sh kind-olm` passes.
