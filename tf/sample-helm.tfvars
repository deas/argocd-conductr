# olm-less test flavor - this is the default. Just run:
#   make apply
# (the Makefile defaults TFVARS to this file, on the default workspace).
# terraform.tfvars is auto-loaded first (proxies, audit);
# values here override it.
env                = "kind-helm"
argo_env           = "kind-helm"
argocd_install     = "helm"
bootstrap_olm      = false
cilium_appset_path = "../envs/kind-helm/appset-infra-helm.yaml"
kind_cluster_name  = "argocd-conductr-helm"

# The sealed-secrets key: the hub's one out-of-git input (gitignored).
bootstrap_path = ["../secret-sealed-secrets.yaml"]

# OCM/submariner are off the hub: no broker token to wait for and export.
export_submariner_broker_secret = false

# The Argo CD server goes on a host port `make apply` picks once per checkout
# and workspace (tf/.argocd-port-<workspace>). The empty list drops any fixed
# mapping a local terraform.tfvars may still carry.
publish_argocd      = true
extra_port_mappings = []
