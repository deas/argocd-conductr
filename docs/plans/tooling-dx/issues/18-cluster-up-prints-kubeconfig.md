# 18 — `make cluster-up` prints the kubeconfig

Status: needs-triage
Blocked by: none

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

- [ ] The output of `make cluster-up` holds no `PRIVATE KEY`, for a new
      cluster and for a replaced one.
- [ ] `make cluster-down` still finds the cluster's name.
