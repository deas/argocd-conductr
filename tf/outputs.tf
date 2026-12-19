output "cluster" {
  value = kind_cluster.default

  description = "Object describing the whole created project"
}

output "broker" {
  value = try(data.external.broker_secret[0].result, null)
}

output "argocd_url" {
  value       = var.publish_argocd ? "http://localhost:${var.argocd_host_port}" : null
  description = "Where the Argo CD server answers on this host, if published"
}
