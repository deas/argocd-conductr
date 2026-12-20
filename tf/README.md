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

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| additional\_keys | Files to use to create secrets | `map(any)` | `{}` | no |
| argocd\_host\_port | Host port for the Argo CD server. `make apply` passes the one kept for this checkout and workspace; never a fixed number in tfvars. | `number` | `0` | no |
| argo\_env | The ArgoCD environment key to use to kickoff the ArgoCD deployments. May be shared across clusters. | `string` | `"kind-olm"` | no |
| argocd\_install | If/How to install ArgoCD | `string` | `"olm"` | no |
| bootstrap\_olm | Should the cluster have OLM before ArgoCD? (Openshift like) | `bool` | `true` | no |
| bootstrap\_path | Path to and additional boostrap manifest. Use this to inject decryption secrets and other resources Argo CD depends on. | `list(string)` | `null` | no |
| broker\_secret\_get | The command to execute to obtain the submariner broker secret | `list(string)` | `[]` | no |
| cilium\_appset\_path | Path to the ArgoCD ApplicationSet to look up the Cilium Application. This is how we choose if we want the Cilium CNI in kind | `string` | `null` | no |
| cilium\_name | Cilium ArgoCD application name in case we are using ArgoCD managed Cilium | `string` | `"cilium"` | no |
| containerd\_config\_patches | Containerd patches to apply to kind nodes | `list(string)` | `[]` | no |
| dns\_hosts | Additional Core DNS Entries we want in kind | `map(string)` | `null` | no |
| env | The cluster environment key to use to kickoff the ArgoCD deployments. Unique per cluster. | `string` | `"kind-olm"` | no |
| export\_ocm\_bootstrap\_secret | Whether we want export/output open cluster management secrets | `bool` | `false` | no |
| export\_submariner\_broker\_secret | Whether we want export/output submariner broker secrets | `bool` | `true` | no |
| extra\_mounts | Extra mount points we want in kind nodes | `list(map(string))` | `[]` | no |
| extra\_port\_mappings | n/a | `list(map(string))` | `[]` | no |
| kind\_cluster\_image | The kind image to use | `string` | `"kindest/node:v1.31.0"` | no |
| kind\_cluster\_name | Cluster name | `string` | `"argocd-conductr"` | no |
| kubeadm\_config\_patches | Kubeadm config patches | `list(string)` | `[]` | no |
| kubeconfig\_linked | kubeconfig file and context for a cluster linked to this one. | <pre>object({<br>    path    = string<br>    context = string<br>  })</pre> | `null` | no |
| kubeconfig\_path | Path to a kubeconfig file of a cluster to use instead of creating a kind instance. | `string` | `null` | no |
| ocm\_bootstrap\_get | The command to execute to obtain the ocm bootstrapsecret | `list(string)` | `[]` | no |
| pod\_subnet | n/a | `string` | `"10.243.0.0/16"` | no |
| publish\_argocd | Publish the Argo CD server (NodePort 31080) on a host port. | `bool` | `false` | no |
| service\_subnet | n/a | `string` | `"10.95.0.0/12"` | no |

## Outputs

| Name | Description |
|------|-------------|
| broker | n/a |
| cluster | Object describing the whole created project |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->