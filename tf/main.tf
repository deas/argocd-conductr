locals {
  kind_cluster_name = var.kind_cluster_name != null ? var.kind_cluster_name : null
  version_env       = var.argo_env != null ? var.argo_env : "kind-olm"
  # argo_env          = var.argo_env ? var.argo_env : "local"
  # TODO: Whoa! The ultimate mess. Can we do better?
  cilium_app     = try([for app in yamldecode(file(var.cilium_appset_path))["spec"]["generators"][0]["matrix"]["generators"][0]["list"]["elements"] : app if app.appName == var.cilium_name][0], null)
  cilium_version = try(local.cilium_app["targetRevision"], null)
  cilium_enabled = local.cilium_version != null
  cilium_values = try([
    file("../apps/infra/cilium/envs/${local.version_env}/values.yaml"),
    yamlencode({
      "hubble" = {
        "metrics" = {
          "dashboards"     = { "enabled" = false },
          "serviceMonitor" = { "enabled" = false }
        },
        "relay" = { "prometheus" = { "serviceMonitor" = { "enabled" = false } } }
      }
    })
  ], [])
  argocd_chart_version = try(yamldecode(file("${path.module}/../envs/${local.version_env}/app-argo-cd.yaml")).spec.sources[0].targetRevision, null)
  broker_secret_get = length(var.broker_secret_get) > 0 ? var.broker_secret_get : ["sh", "-c", format(<<EOT
"%s/tools/get-secret.sh"
EOT
  , abspath(path.module))]
  ocm_bootstrap_get = length(var.ocm_bootstrap_get) > 0 ? var.ocm_bootstrap_get : ["sh", "-c", format(<<EOT
"%s/tools/get-ocm-bs.sh"
EOT
  , abspath(path.module))]
  # TODO:: Fix confusing local/var naming
  argo_bootstrap_files = [for f in tolist(fileset(path.module, "../apps/infra/argo-cd/envs/${local.version_env}/configmap-**.yaml")) : format("%s/%s", abspath(path.module), f)]
  bootstrap_path       = concat(var.bootstrap_path != null ? var.bootstrap_path : [], local.argo_bootstrap_files)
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
  name           = local.kind_cluster_name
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
      disable_default_cni = local.cilium_enabled # do not install kindnet for cilium
      # kube_proxy_mode     = local.cilium_enabled ? "none" : "iptables"
      # "none"  breaks cilium installation these days
    }
  }
}

data "external" "broker_secret" {
  count      = var.export_submariner_broker_secret && var.argocd_install == "helm" ? 1 : 0
  program    = local.broker_secret_get
  depends_on = [module.argocd_helm]
  query = {
    resource  = "secret/submariner-k8s-broker-client-token"
    namespace = "submariner-k8s-broker"
    timeout   = "300"
  }
}

data "external" "ocm_bootstrap" {
  count      = var.export_ocm_bootstrap_secret ? 1 : 0
  program    = local.ocm_bootstrap_get
  depends_on = [module.argocd_helm]
  query = {
    context   = local.kind_cluster_name
    sa        = "cluster-bootstrap"
    namespace = "open-cluster-management"
    timeout   = "300"
    server    = "https://${var.kind_cluster_name}-control-plane:6443"
  }
}

# kubectl more robust then kubernetes resource with regards to "make quick-destroy" leaving the linked resource in place
resource "kubectl_manifest" "bootstrap_hub_kubeconfig" {
  count    = var.export_ocm_bootstrap_secret ? 1 : 0
  provider = kubectl.linked
  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Secret"
    metadata = {
      name      = "bootstrap-hub-kubeconfig"
      namespace = "open-cluster-management-agent"
    }
    data = {
      # https://ocm-hub-control-plane:6443"
      kubeconfig = base64encode(yamlencode({
        "clusters" = [
          {
            "cluster" = {
              "certificate-authority-data" = data.external.ocm_bootstrap[0].result["certificate-authority-data"]
              "server"                     = data.external.ocm_bootstrap[0].result["server"]
            }
            "name" = "hub"
          }
        ]

        "contexts" = [
          {
            "context" = {
              "cluster"   = "hub"
              "namespace" = "default"
              "user"      = "bootstrap"
            }
            "name" = "bootstrap"
          }
        ]
        "current-context" = "bootstrap"
        "preferences"     = {}
        "users" = [
          {
            "name" = "bootstrap"
            "user" = {
              "token" = data.external.ocm_bootstrap[0].result["token"]
            }
          }
        ]
      }))
    }
    type = "Opaque"
    }
  )
}

# TODO: We should probably replace this with our very own crs-approver deployment/helm_release
#resource "null_resource" "ocm_hub_approval" {
#  count      = 0 # var.export_ocm_bootstrap_secret ? 1 : 0
#  depends_on = [kubectl_manifest.bootstrap_hub_kubeconfig]
#  provisioner "local-exec" {
#    command = "${path.module}/tools/approve-ocm-csr.sh spoke 300"
#  }
#}

resource "helm_release" "linked_submariner" {
  count    = var.kubeconfig_linked != null ? 1 : 0
  provider = helm.linked
  # atomic           = true
  create_namespace = true
  name             = "submariner-operator"
  repository       = "../apps/infra"
  chart            = "submariner-operator"
  namespace        = "submariner-operator"
  upgrade_install  = true # "make quick-destroy" does not remove linked helm release
  values = [yamlencode(
    {
      "broker" = {
        "server"    = data.external.broker_secret[0].result["broker_server"]
        "token"     = data.external.broker_secret[0].result["token"]
        "namespace" = data.external.broker_secret[0].result["namespace"]
        "ca"        = data.external.broker_secret[0].result["ca.crt"]
        # "globalnet" = null
      }
      "postInstallJob" = {
        "enabled" = false
      }
      "submariner" = {
        "clusterId" = "linked"
        #"clusterCidr" = null
        #"serviceCidr" = null
        #"globalCidr" = null
        "natEnabled" = "false"
      }
      "ipsec" = {
        "psk" = "dummy"
      }
    }

  )] #var.values
  #set_sensitive = {
  #  name  = ""
  #  value = ""
  #}
}

# External-cluster mode (var.kubeconfig_path set => kind_cluster.default is
# count=0, e.g. make vind-up): the k8s/helm/kubectl providers reach the cluster
# through the KUBECONFIG env, not through parsed kubeconfig attributes. A former
# module "kubeconfig" that base64-decoded certificate-authority-data lived here;
# it was unused by any provider and crashed on CA-less kubeconfigs (vcluster's
# docker driver emits insecure-skip-tls-verify), so it was removed. See
# docs/vind.md and tf/vind-helm.tfvars.

# TODO: Could wrap this in a module providing default values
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
  bootstrap_path   = local.bootstrap_path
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
  bootstrap_path   = local.bootstrap_path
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

# Bare minimum to get CNI up here (Won't work via argocd)
resource "helm_release" "cilium" {
  count      = local.cilium_enabled ? 1 : 0
  name       = var.cilium_name
  repository = try(local.cilium_app["repoURL"], null)
  chart      = "cilium"
  version    = local.cilium_version
  namespace  = "kube-system"
  values     = local.cilium_values
}

# LoadBalancer Services on kind: our preference is cloud-provider-kind
# (https://github.com/kubernetes-sigs/cloud-provider-kind), a host-side helper
# that assigns external IPs to type=LoadBalancer Services across all local kind
# clusters at once - no in-cluster CRDs or address-pool bookkeeping. It runs as
# a background process on the host, not as Terraform-managed cluster resources,
# so it is intentionally not provisioned here. MetalLB used to live here and was
# removed (never enabled - var.metallb defaulted to false everywhere).
