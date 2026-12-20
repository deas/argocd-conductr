# 08 — kind-olm's tracked tfvars assume this machine's registry caches

Status: claimed @claude
Blocked by: none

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

- [ ] The chosen option is in place; if 1, a live `make cluster-olm-up`
      without caches gets every app Synced/Healthy.
