# opentofu infra for argocd conductr

## Usage

The root `Makefile` is the front door (`make cluster-up`,
`make cluster-workload-up`, `make cluster-olm-up`, `make cluster-down`,
`make vind-up`); it selects
the workspace (only while it runs, `tools/in-tofu-workspace`) and var-file and
runs this directory's `make apply` / `make quick-destroy`, which act on the
selected workspace. Run those directly only for the cases it does not cover:

```shell
make apply                                 # TFVARS defaults to sample-helm.tfvars
make apply TFVARS=terraform-batman.tfvars  # kind-olm flavor, in workspace olm (what make cluster-olm-up runs)
make quick-destroy
```

A plain cold `tofu apply` fails: the kubectl provider needs a reachable
cluster at plan time, so `make apply` creates `kind_cluster.default` first,
then reconciles the rest.

| Workspace | Var-file | Cluster |
| --- | --- | --- |
| `default` | `sample-helm.tfvars` | the hub, kind `argocd-conductr-helm` (`envs/kind-helm`) |
| `workload` | `workload.tfvars` | kind `argocd-conductr-workload` (`envs/workload`, root app on its Gate `stage/cluster-prod`: `gitops_revision`) |
| `vind` | `vind-helm.tfvars` | external vind cluster (`envs/vind-helm`, see `docs/vind.md`) |
| `olm` | `terraform-batman.tfvars` | kind `argocd-conductr` (`envs/kind-olm`) |

`terraform.tfvars` is optional and gitignored; tofu auto-loads it before the
var-file, so put local settings there (mirrors, mounts, `bootstrap_path`,
see `sample.tfvars`). The var-file wins where both set a value.

When the var-file sets `publish_argocd = true` (as `sample-helm.tfvars`
does), `make apply` publishes the Argo CD server on a host port picked once per
checkout and workspace (kept in `.argocd-port-<workspace>`) and prints its URL.
If something else holds that port the apply refuses;
`make repick-argocd-port` picks another, and the next apply recreates the
cluster on it. `terraform-batman.tfvars` (kind-olm) does not set it yet: it
maps NodePort 31080 to the fixed host port 11080 (see the Backlog,
`docs/TODO.md`). The Argo CD operator's CR cannot fix the NodePort, so the
cluster picks one; after `make cluster-olm-up`, pin it to 31080 once with
`../tools/in-tofu-workspace olm make argocd-update-nodeport` (from `tf/`).

## LoadBalancer Services on kind

When running on kind, our preference for `type: LoadBalancer` Services is
[cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind)
rather than MetalLB. It runs as a host-side helper that assigns external IPs to
LoadBalancer Services across all local kind clusters at once, with no in-cluster
CRDs or address-pool configuration to maintain. Because it lives on the host
(not as cluster resources), this module does not provision it: the root
`make cluster-*` targets start it after the apply (`make cloud-provider-kind`),
and restart it when it predates the cluster just created. MetalLB support was
removed - it was never enabled.

## Inputs and outputs

See `variables.tf` and `outputs.tf`; each one carries its description.
