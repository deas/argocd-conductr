---
id: ARGO-45
title: >-
  olm-operators 08: kind-olm's tracked tfvars assume this machine's registry
  caches
status: done
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:15Z'
field_updated_at:
  content: '2027-01-01T12:12:15.782Z'
labels: []
milestone: m-8
dependencies: []
documentation:
  - docs/plans/olm-operators/spec.md
type: task
ordinal: 45000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: done
  - at: '2027-01-01T12:12:15Z'
    checked: {ac: [1]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** `make cluster-olm-up` works on a machine without
pull-through registry caches, as `make cluster-up` does.

`tf/terraform-batman.tfvars` (tracked) sets `containerd_config_patches`
that point the node at `docker-proxy:5000`, `quay-proxy:5000`,
`k8s-proxy:5000`, `ghcr-proxy:5000` and `registry:5000`. The README and
AGENTS.md say the caches are opt-in per machine, in the gitignored
`tf/terraform.tfvars`, and the Hub's and workload's var-files set none on
purpose. On 2026-12-20 the caches were up here, so the live run passed. The
same var-file also turns on API-server audit logging, which the Hub does not
have.

Options, for a human to pick:

1. Move the patches out of `terraform-batman.tfvars`, as the Hub does: a
   machine opts in through its own `tf/terraform.tfvars`. Note that
   changing the patches recreates the cluster on its next apply.
2. Keep them: kind-olm is tied to its owner's machine. Document that.

Status before the conversion: done — option 1, caches moved out
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The chosen option is in place; if 1, a live `make cluster-olm-up` without caches gets every app Synced/Healthy.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:15Z

---

2026-12-20 — Decided: option 1. `terraform-batman.tfvars` sets no
`containerd_config_patches`; a comment there points at the opt-in
(`tf/terraform.tfvars`, example in `tf/sample.tfvars`). README and AGENTS.md
updated. Checked live: `make cluster-olm-up` replaced the cluster. The new
node's containerd has no registry mirrors, so it pulled every image straight
from the registries, and all 20 apps were Synced/Healthy about 3.5 min after
the Gitea switch (Grafana's datasources briefly Degraded until its instance
was ready). The same fresh cluster also showed olm-operators 04 (no
`cluster-manager` CSV or OCM CRD), 07 (empty `argocd-tls-certs-cm`) and
git-server 04 (the root app on a new push in 2s, no hard refresh).

---
<!-- COMMENTS:END -->
