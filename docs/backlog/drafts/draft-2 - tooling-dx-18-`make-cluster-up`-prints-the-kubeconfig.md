---
id: DRAFT-2
title: 'tooling-dx 18: `make cluster-up` prints the kubeconfig'
status: Draft
assignee: []
created_date: '2027-01-01T12:12:10Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**Why:** `tofu apply` prints the module's outputs, and `cluster`
(`tf/outputs.tf`) is the whole `kind_cluster` resource: its kubeconfig, client
certificate and private key land in the terminal, and in any log or recording
of it. A plan that replaces the cluster prints the old ones too. The key opens
only a local, disposable cluster whose API server listens on localhost, but
pasting the output into an issue would publish it. Found while recording
Ticket 11.

**What to build (proposed):** the output no longer shows credentials, for
example `sensitive = true` on `cluster`. `tofu output -json cluster`, which
`tf/Makefile` reads, still works with that.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The output of `make cluster-up` holds no `PRIVATE KEY`, for a new cluster and for a replaced one.
- [ ] #2 `make cluster-down` still finds the cluster's name.
<!-- AC:END -->
