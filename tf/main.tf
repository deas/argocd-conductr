# Tofu installs the same cilium Argo CD later takes over: the chart and version
# from the flavor's appset element, the values from the files Argo CD syncs.
locals {
  cilium_enabled = var.cilium_appset_path != null
  cilium_app = local.cilium_enabled ? one([
    for app in yamldecode(file(var.cilium_appset_path)).spec.generators[0].matrix.generators[0].list.elements :
    app if app.appName == "cilium"
  ]) : null
  cilium_values = [
    file("${path.module}/../apps/infra/cilium/values.yaml"),
    file("${path.module}/../apps/infra/cilium/envs/kind/values.yaml"),
    # No ServiceMonitor CRDs yet at bootstrap
    yamlencode({
      "hubble" = {
        "metrics" = {
          "dashboards"     = { "enabled" = false },
          "serviceMonitor" = { "enabled" = false }
        },
        "relay" = { "prometheus" = { "serviceMonitor" = { "enabled" = false } } }
      }
    })
  ]
  argocd_chart_version = try(yamldecode(file("${path.module}/../envs/${var.argo_env}/app-argo-cd.yaml")).spec.sources[0].targetRevision, null)
  argo_bootstrap_files = [for f in tolist(fileset(path.module, "../apps/infra/argo-cd/envs/${var.argo_env}/configmap-**.yaml")) : format("%s/%s", abspath(path.module), f)]
  # Applied before the root app: the out-of-git inputs plus the flavor's
  # configmaps Argo CD needs at start
  bootstrap_manifests = concat(var.bootstrap_path, local.argo_bootstrap_files)
}

# kubeadm binds control-plane metrics to 127.0.0.1; Prometheus needs them on
# the node IP or its TargetDown alerts fire forever (kubeadm v1beta3 maps).
locals {
  control_plane_metrics_patches = [
    <<-EOF
    kind: ClusterConfiguration
    controllerManager:
      extraArgs:
        bind-address: "0.0.0.0"
    scheduler:
      extraArgs:
        bind-address: "0.0.0.0"
    etcd:
      local:
        extraArgs:
          listen-metrics-urls: "http://0.0.0.0:2381"
    EOF
    ,
    <<-EOF
    kind: KubeProxyConfiguration
    metricsBindAddress: "0.0.0.0:10249"
    EOF
  ]
}

# The Argo CD server's NodePort, published on the host port `make apply` kept
# for this checkout and workspace (tools/argocd-port), never a fixed one.
locals {
  port_mappings = concat(var.extra_port_mappings, var.publish_argocd ? [{
    container_port = "31080"
    host_port      = tostring(var.argocd_host_port)
  }] : [])
}

resource "kind_cluster" "default" {
  name           = var.kind_cluster_name
  count          = var.kubeconfig_path == null ? 1 : 0
  wait_for_ready = !local.cilium_enabled
  lifecycle {
    precondition {
      condition     = !var.publish_argocd || var.argocd_host_port > 0
      error_message = "publish_argocd needs argocd_host_port; run `make apply`, which passes this checkout's kept port."
    }
  }
  kind_config {
    kind                      = "Cluster"
    api_version               = "kind.x-k8s.io/v1alpha4"
    containerd_config_patches = var.containerd_config_patches
    feature_gates             = {}
    node {
      role                   = "control-plane"
      labels                 = { "submariner.io/gateway" = true }
      image                  = var.kind_cluster_image
      kubeadm_config_patches = concat(local.control_plane_metrics_patches, var.kubeadm_config_patches)
      dynamic "extra_mounts" {
        for_each = var.extra_mounts
        content {
          container_path = extra_mounts.value["container_path"]
          host_path      = extra_mounts.value["host_path"]
        }
      }
      dynamic "extra_port_mappings" {
        for_each = local.port_mappings
        content {
          container_port = extra_port_mappings.value["container_port"]
          host_port      = extra_port_mappings.value["host_port"]
        }
        # optional: set the bind address on the host
        # 0.0.0.0 is the current default
        # listen_address = "127.0.0.1"
        # optional: set the protocol to one of TCP, UDP, SCTP.
        # TCP is the default
        # protocol =  "TCP"
      }
    }
    runtime_config = {}
    networking {
      dns_search     = tolist([])
      pod_subnet     = var.pod_subnet
      service_subnet = var.service_subnet
      # By default, kind uses 10.244.0.0/16 pod subnet for IPv4 and fd00:10:244::/56 pod subnet for IPv6.
      disable_default_cni = local.cilium_enabled                       # do not install kindnet for cilium
      kube_proxy_mode     = local.cilium_enabled ? "none" : "iptables" # cilium replaces it
    }
  }
}

# External-cluster mode (var.kubeconfig_path set => kind_cluster.default is
# count=0, e.g. make vind-up): the k8s/helm/kubectl providers reach the cluster
# through the KUBECONFIG env, not through parsed kubeconfig attributes. A former
# module "kubeconfig" that base64-decoded certificate-authority-data lived here;
# it was unused by any provider and crashed on CA-less kubeconfigs (vcluster's
# docker driver emits insecure-skip-tls-verify), so it was removed. See
# docs/vind.md and tf/vind-helm.tfvars.

resource "helm_release" "olm" {
  count      = (var.bootstrap_olm || var.argocd_install == "olm") ? 1 : 0
  name       = "olm"
  repository = "oci://ghcr.io/cloudtooling/helm-charts"
  chart      = "olm"
  version    = "0.30.0"
  # namespace  = "olm"
  values = [file("${path.module}/values-olm.yaml")]
}

# Needed as a dep when we we bootstrap both : OLM and ArgoCD OLM. The latter module depends on the subscription
data "kubernetes_resource" "subscription_crd" {
  count       = (var.bootstrap_olm || var.argocd_install == "olm") ? 1 : 0
  api_version = "apiextensions.k8s.io/v1"
  kind        = "CustomResourceDefinition"

  metadata {
    name = "subscriptions.operators.coreos.com"
  }
  depends_on = [helm_release.olm[0]]
}

module "argocd_olm" {
  # source = "../../terraform-modules/argocd-olm"
  count           = var.argocd_install == "olm" ? 1 : 0
  source          = "github.com/deas/terraform-modules//argocd-olm?ref=main"
  namespace       = "argocd"
  argocd_instance = file("${path.module}/../apps/infra/argo-cd/envs/${var.argo_env}/argocd-argocd.yaml")
  subscription = {
    yaml_body    = file("${path.module}/../apps/infra/argo-cd-operator/base/subscription-argo-cd-operator.yaml")
    crd_dep_hack = data.kubernetes_resource.subscription_crd[0].object.metadata.name
  }
  bootstrap_path   = local.bootstrap_manifests
  cluster_manifest = var.env != null ? templatefile("${path.module}/../envs/app-root.tmpl.yaml", { env = var.env }) : null
  additional_keys  = var.additional_keys
  # Beware of module level deps! Breads dynamic module internal bits (e.g. for_each) 
  # depends_on       = [helm_release.olm[0]]
  # local.bootstrap will be known only after apply
  # local.argocd_cluster will be known only after apply
}


module "argocd_helm" {
  # source = "../../terraform-modules/argocd"
  count         = var.argocd_install == "helm" ? 1 : 0
  source        = "github.com/deas/terraform-modules//argocd?ref=main"
  namespace     = "argocd"
  chart_version = local.argocd_chart_version
  values = [
    file("${path.module}/../apps/infra/argo-cd/values.yaml"),
    var.env != null ? file("${path.module}/../apps/infra/argo-cd/envs/${var.argo_env}/values.yaml") : "",
    file("${path.module}/../apps/infra/argo-cd/bootstrap-override-values.yaml")
  ]
  bootstrap_path   = local.bootstrap_manifests
  cluster_manifest = var.env != null ? templatefile("${path.module}/../envs/app-root.tmpl.yaml", { env = var.env }) : null
  additional_keys  = var.additional_keys
  # Keep the flux bits around for reference - for the moment
  # local.additional_keys
  # tls_key = {
  #  private = file(var.id_rsa_fluxbot_ro_path)
  #  public  = file(var.id_rsa_fluxbot_ro_pub_path)
  #}
  #tls_key = {
  #  private = module.secrets.secret["id-rsa-fluxbot-ro"].secret_data
  #  public  = module.secrets.secret["id-rsa-fluxbot-ro-pub"].secret_data
  #}
  #providers = {
  #  kubernetes = kubernetes
  #  kubectl    = kubectl
  #  helm       = helm
  #}
}

# Be careful with this module. It will patch coredns configmap ;)
module "coredns" {
  # source = "../../terraform-modules/coredns"
  source = "github.com/deas/terraform-modules//coredns?ref=main"
  hosts  = var.dns_hosts
  count  = var.dns_hosts != null ? 1 : 0
  #providers = {
  #  kubectl = kubectl
  #}
}

# cilium's Gateway API controller needs the CRDs at start; Argo CD's gateway-api
# app owns them afterwards.
data "kubectl_file_documents" "gateway_api_crds" {
  content = file("${path.module}/../apps/infra/gateway-api/base/standard-install.yaml")
}

resource "kubectl_manifest" "gateway_api_crds" {
  for_each          = local.cilium_enabled ? data.kubectl_file_documents.gateway_api_crds.manifests : {}
  yaml_body         = each.value
  server_side_apply = true
  force_conflicts   = true
}

# Without kube-proxy, cilium reaches the API server at the control-plane node,
# whose name is per cluster; the shared values point at this ConfigMap.
resource "kubernetes_config_map_v1" "cilium_k8s_service" {
  count = local.cilium_enabled ? 1 : 0
  metadata {
    name      = "cilium-k8s-service"
    namespace = "kube-system"
  }
  data = {
    host = "${var.kind_cluster_name}-control-plane"
  }
}

# Bare minimum to get CNI up here (Won't work via argocd)
resource "helm_release" "cilium" {
  count      = local.cilium_enabled ? 1 : 0
  name       = "cilium"
  repository = local.cilium_app.repoURL
  chart      = "cilium"
  version    = local.cilium_app.targetRevision
  namespace  = "kube-system"
  values     = local.cilium_values
  depends_on = [kubectl_manifest.gateway_api_crds, kubernetes_config_map_v1.cilium_k8s_service]
  lifecycle {
    precondition {
      condition     = local.cilium_app != null
      error_message = "cilium_appset_path has no cilium element: set it to an appset that pins cilium, or to null for no cilium."
    }
  }
}

# LoadBalancer Services (the Hub's Gateway) get their IP from cloud-provider-kind,
# a host-side container shared by every kind cluster on the Docker daemon; the
# root Makefile's cluster-* targets start it (tools/cloud-provider-kind).
