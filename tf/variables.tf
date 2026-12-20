variable "env" {
  type        = string
  description = "The cluster environment key to use to kickoff the ArgoCD deployments. Unique per cluster."
  default     = "kind-olm"
}

variable "argo_env" {
  type        = string
  description = "The ArgoCD environment key to use to kickoff the ArgoCD deployments. May be shared across clusters."
  default     = "kind-olm"
}

variable "pod_subnet" {
  type    = string
  default = "10.243.0.0/16"
}

variable "service_subnet" {
  type    = string
  default = "10.95.0.0/12"
}

variable "argocd_install" {
  description = "If/How to install ArgoCD"
  type        = string

  validation {
    condition     = var.argocd_install == null || var.argocd_install == "helm" || var.argocd_install == "olm"
    error_message = "The argocd_install must be one of 'helm', 'olm' or null."
  }
  default  = "olm"
  nullable = true
}

variable "kind_cluster_name" {
  type        = string
  description = "Cluster name"
  default     = "argocd-conductr" # TODO: Use environment instead?
}

variable "export_submariner_broker_secret" {
  type        = bool
  description = "Whether we want export/output submariner broker secrets"
  default     = true
}
variable "broker_secret_get" {
  type        = list(string)
  description = "The command to execute to obtain the submariner broker secret"
  default     = []
}
variable "export_ocm_bootstrap_secret" {
  type        = bool
  description = "Whether we want export/output open cluster management secrets"
  default     = false
}

variable "ocm_bootstrap_get" {
  type        = list(string)
  description = "The command to execute to obtain the ocm bootstrapsecret"
  default     = []
}

variable "kind_cluster_image" {
  type        = string
  description = "The kind image to use"
  default     = "kindest/node:v1.31.0"
}

variable "kubeconfig_path" {
  type        = string
  description = "Path to a kubeconfig file of a cluster to use instead of creating a kind instance."
  default     = null
}

variable "kubeconfig_linked" {
  type = object({
    path    = string
    context = string
  })
  nullable = true
  default  = null
  #type = string
  description = "kubeconfig file and context for a cluster linked to this one."
}

# localhost (default) env deploys cluster-manager by default
variable "bootstrap_olm" {
  type        = bool
  default     = true
  description = "Should the cluster have OLM before ArgoCD? (Openshift like)"
}
variable "bootstrap_path" {
  type        = list(string)
  default     = null
  description = "Paths to additional bootstrap manifests. Use this to inject decryption secrets and other resources Argo CD depends on."

  validation {
    condition     = alltrue([for path in coalesce(var.bootstrap_path, []) : fileexists(path)])
    error_message = "A bootstrap_path file is missing (paths are relative to tf/). The hub needs the out-of-git sealed-secrets key at ../secret-sealed-secrets.yaml - see README 'Secrets'."
  }
}

#variable "submariner_name" {
#  type        = string
#  default     = "submariner-operator"
#  description = "Submariner ArgoCD application name where we create the Submariner linked its Broker"
#}

variable "cilium_name" {
  type        = string
  description = "Cilium ArgoCD application name in case we are using ArgoCD managed Cilium"
  default     = "cilium"
}

# TODO: Can probably be figured out/removed
variable "cilium_appset_path" {
  type        = string
  description = "Path to the ArgoCD ApplicationSet to look up the Cilium Application. This is how we choose if we want the Cilium CNI in kind"
  default     = null # "envs/kind-olm/appset-infra-helm.yaml"
}

variable "containerd_config_patches" {
  type        = list(string)
  description = "Containerd patches to apply to kind nodes"
  default     = []
}


variable "kubeadm_config_patches" {
  type        = list(string)
  description = "Kubeadm config patches"
  default     = []
}

variable "additional_keys" {
  type        = map(any)
  description = "Files to use to create secrets "
  default     = {}
}

variable "dns_hosts" {
  type        = map(string)
  description = "Additional Core DNS Entries we want in kind"
  default     = null
}

variable "extra_mounts" {
  type        = list(map(string))
  description = "Extra mount points we want in kind nodes"
  default     = []
}
variable "extra_port_mappings" {
  type    = list(map(string))
  default = []
}
variable "publish_argocd" {
  type        = bool
  default     = false
  description = "Publish the Argo CD server (NodePort 31080) on a host port."
}
variable "argocd_host_port" {
  type        = number
  default     = 0
  description = "Host port for the Argo CD server. `make apply` passes the one kept for this checkout and workspace; never a fixed number in tfvars."
}
