# vind (vCluster in Docker) flavor of the helm-based default cluster.
#
# Instead of a kind node, the substrate is a "vcluster standalone" running in
# Docker (a KinD alternative, see docs/vind.md). We point the OpenTofu module
# at that cluster in EXTERNAL-CLUSTER mode: kubeconfig_path is set, so
# kind_cluster.default is count=0 and the k8s/helm/kubectl providers read that
# kubeconfig (tools/vind.sh writes it to tf/argocd-conductr-vind-config).
#
# Driven by tools/vind.sh (make vind-up / vind-down):
#   vcluster create ... --driver docker
#   tofu workspace select -or-create vind
#   tofu apply -var-file=vind-helm.tfvars -var kubeconfig_path=<vind kubeconfig>
#
# NOTE: terraform.tfvars (optional, local) is auto-loaded first; the values
# below override it for this flavor.
env      = "vind-helm" # root app path envs/vind-helm (kind-helm minus cilium)
argo_env = "kind-helm" # reuse the kind-helm class's argo-cd values + bootstrap

# Your own sealed-secrets key, optional (gitignored): used when the file exists.
bootstrap_path = ["../secret-sealed-secrets.yaml"]

argocd_install = "helm"
bootstrap_olm  = false # override terraform.tfvars (it defaults the olm flavor on)

# External-cluster mode: use the vind kubeconfig instead of creating a kind node.
# Relative to the tf/ module dir; tools/vind.sh writes it here. Covered by tf/.gitignore (*-config).
kubeconfig_path   = "argocd-conductr-vind-config"
kind_cluster_name = "argocd-conductr-vind" # inert here (kind_cluster count=0), for labelling only

# Cilium OFF: the vind substrate already ships a working CNI (flannel), so we
# neither bootstrap cilium via tofu (cilium_appset_path unset => cilium_enabled
# false) nor let Argo CD manage it (envs/vind-helm omits the cilium element).
# null overrides the cilium_appset_path that terraform.tfvars sets.
cilium_appset_path = null

# kind-only knobs are inert in external-cluster mode (they only feed the
# count=0 kind_cluster resource) - zero them so an inherited terraform.tfvars
# value can never surprise us.
extra_mounts              = []
extra_port_mappings       = []
kubeadm_config_patches    = []
containerd_config_patches = []
