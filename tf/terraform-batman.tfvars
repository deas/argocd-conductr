env               = "kind-olm"
kind_cluster_name = "argocd-conductr"
# dns_hosts = { "192.168.1.121" = "proxy.local" }
# kubeconfig_path = "/home/deas/.kube/config"
bootstrap_path     = ["../secret-sealed-secrets.yaml"]
cilium_appset_path = "../envs/kind-olm/appset-infra-helm.yaml"
bootstrap_olm      = true
# argocd_install = "olm"

#additional_keys = {
#  "sops-age" = { "keys.txt" = "../sample-key.txt" }
#  "sops-gpg" = { "sops.asc" = "../keys/argocd-conductr-priv.asc" }
#}

extra_mounts = [
  {
    "container_path" = "/etc/kubernetes/audit-policy.yaml"
    "host_path"      = "./assets/audit-policy.yaml"
  } #,
  #{
  #  "container_path" = "/etc/ssl/certs/ca-certificates.crt"
  #  "host_path"      = "/etc/ssl/certs/ca-certificates.crt"
  #}
]


# cluster = "local"
extra_port_mappings = [
  #   {
  #     container_port = 30080
  #     host_port      = 3000 # Grafana
  #   },
  #   {
  #     container_port = 30180
  #     host_port      = 3100 # Loki
  #   },
  #   {
  #     container_port = 30280
  #     host_port      = 9411 # Zipkin
  #   },
  #   {
  #     container_port = 30380
  #     host_port      = 10080 # Istio-Ingress
  #   },
  #   {
  #     container_port = 30580
  #     host_port      = 10280 # Hubble-UI
  #   }
  {
    container_port = 31080
    host_port      = 11080 # ArgoCD Server
  }
]
#
# Registry caches are opt-in per machine: containerd_config_patches in the
# gitignored terraform.tfvars (example in sample.tfvars), as for the Hub


kubeadm_config_patches = [
  <<-EOF
        kind: ClusterConfiguration
        apiServer:
          extraArgs:
            audit-log-path: "/var/log/k8s/audit.log"
            audit-log-maxage: "30"
            audit-log-maxbackup: "10"
            audit-log-maxsize: "100"
            audit-policy-file: "/etc/kubernetes/audit-policy.yaml"
          extraVolumes:
          - name: "audit-log"
            hostPath: "/var/log/k8s"
            mountPath: "/var/log/k8s"
            readOnly: false 
            pathType: DirectoryOrCreate
          - name: "audit-config"
            hostPath: "/etc/kubernetes/audit-policy.yaml"
            mountPath: "/etc/kubernetes/audit-policy.yaml"
            readOnly: true
            pathType: File
EOF
]
