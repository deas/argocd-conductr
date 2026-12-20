# opentofu infra for argocd conductr

## Usage

The root `Makefile` is the front door (`make cluster-up`,
`make cluster-workload-up`, `make cluster-down`, `make vind-up`); it selects
the workspace and var-file and runs this directory's `make apply` /
`make quick-destroy`. Run those directly only for the cases it does not cover:

```shell
make apply                                 # TFVARS defaults to sample-helm.tfvars
make apply TFVARS=terraform-batman.tfvars  # kind-olm flavor, in its own workspace
make quick-destroy
```

A plain cold `tofu apply` fails: the kubectl provider needs a reachable
cluster at plan time, so `make apply` creates `kind_cluster.default` first,
then reconciles the rest.

| Workspace | Var-file | Cluster |
| --- | --- | --- |
| `default` | `sample-helm.tfvars` | the hub, kind `argocd-conductr-helm` (`envs/kind-helm`) |
| `workload` | `workload.tfvars` | kind `argocd-conductr-workload` (`envs/workload`) |
| `vind` | `vind-helm.tfvars` | external vind cluster (`envs/vind-helm`, see `docs/vind.md`) |
| your choice | `terraform-batman.tfvars` | kind `argocd-conductr` (`envs/kind-olm`) |

`terraform.tfvars` is optional and gitignored; tofu auto-loads it before the
var-file, so put local settings there (mirrors, mounts, `bootstrap_path`,
see `sample.tfvars`). The var-file wins where both set a value.

When the var-file sets `publish_argocd = true` (as `sample-helm.tfvars`
does), `make apply` publishes the Argo CD server on a host port picked once per
checkout and workspace (kept in `.argocd-port-<workspace>`) and prints its URL.
If something else holds that port the apply refuses;
`make repick-argocd-port` picks another, and the next apply recreates the
cluster on it.

## LoadBalancer Services on kind

When running on kind, our preference for `type: LoadBalancer` Services is
[cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind)
rather than MetalLB. It runs as a host-side helper that assigns external IPs to
LoadBalancer Services across all local kind clusters at once, with no in-cluster
CRDs or address-pool configuration to maintain. Because it lives on the host
(not as cluster resources), it is run out-of-band and is not provisioned by this
Terraform. MetalLB support was removed - it was never enabled.

## Inputs and outputs

See `variables.tf` and `outputs.tf`; each one carries its description.
