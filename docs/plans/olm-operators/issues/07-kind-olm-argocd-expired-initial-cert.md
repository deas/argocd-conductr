# 07 — kind-olm's ArgoCD CR carries an expired placeholder certificate

Status: claimed @claude
Blocked by: none

**What to build:** kind-olm's Argo CD trusts no stale TLS certificate.

`spec.tls.initialCerts` in kind-olm's `ArgoCD` resource
(`apps/infra/argo-cd/envs/kind-olm`) maps a host named `foo` to a
kube-apiserver certificate from an old kind cluster, valid 2025-05-26 to
2026-05-26. It is expired, and no repo host is called `foo`, so it looks like
an example left in place. tofu reads the same file to bootstrap the
instance (module `argocd_olm`).

- [ ] The `foo` entry is gone, or replaced by a certificate a repo host
      really uses.
- [ ] `tools/validate.sh kind-olm` passes.
- [ ] Live, if kind-olm is up: the `argo-cd` app is Synced/Healthy and
      `argocd-tls-certs-cm` has no `foo` entry.
