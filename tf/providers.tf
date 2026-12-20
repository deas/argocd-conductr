locals {
  host                   = try(kind_cluster.default[0].endpoint, null)
  client_certificate     = try(kind_cluster.default[0].client_certificate, null)
  client_key             = try(kind_cluster.default[0].client_key, null)
  cluster_ca_certificate = try(kind_cluster.default[0].cluster_ca_certificate, null)
  load_config_file       = local.host == null
}

# A kind cluster from this module is reached through its endpoint and certs;
# an external one (var.kubeconfig_path, e.g. vind) through its kubeconfig,
# named here so no provider falls back to its own env var.
provider "kubernetes" {
  config_path            = var.kubeconfig_path
  host                   = local.host
  client_certificate     = local.client_certificate
  client_key             = local.client_key
  cluster_ca_certificate = local.cluster_ca_certificate
}

provider "kubectl" {
  alias          = "linked"
  config_path    = var.kubeconfig_linked != null ? var.kubeconfig_linked.path : null
  config_context = var.kubeconfig_linked != null ? var.kubeconfig_linked.context : null
}

provider "kubectl" {
  config_path            = var.kubeconfig_path
  host                   = local.host
  client_certificate     = local.client_certificate
  client_key             = local.client_key
  cluster_ca_certificate = local.cluster_ca_certificate
  load_config_file       = local.load_config_file
}

provider "helm" {
  # helm provider v3 turned the nested `kubernetes` block into an attribute
  kubernetes = {
    config_path            = var.kubeconfig_path
    host                   = local.host
    client_certificate     = local.client_certificate
    client_key             = local.client_key
    cluster_ca_certificate = local.cluster_ca_certificate
  }
}

provider "helm" {
  alias = "linked"
  kubernetes = {
    config_path    = var.kubeconfig_linked != null ? var.kubeconfig_linked.path : null
    config_context = var.kubeconfig_linked != null ? var.kubeconfig_linked.context : null
  }
}

