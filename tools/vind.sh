#!/usr/bin/env bash
# vind (vCluster in Docker) bring-up / tear-down for the helm-flavor default
# cluster - a KinD alternative that runs a "vcluster standalone" Kubernetes
# straight in Docker (no host cluster needed). See docs/vind.md.
#
#   up         create the vind cluster, export its kubeconfig to
#              tf/<name>-config, then reconcile the helm-flavor Argo CD stack
#              onto it via the OpenTofu module in external-cluster mode
#              (kubeconfig_path => kind_cluster count=0)
#   kubeconfig (re)export the vind kubeconfig to tf/<name>-config and print its path
#   down       remove the tofu-tracked resources from state, delete the vind
#              cluster, drop the exported kubeconfig
#
# The vcluster API is published on a stable host port by the docker driver, so
# the exported kubeconfig (insecure-skip-tls-verify, no background proxy) stays
# valid for tofu/helm/kubectl on this host for the life of the cluster.
set -euo pipefail

name=${VIND_NAME:-argocd-conductr-vind}
workspace=${VIND_WORKSPACE:-vind}
tfvars=${VIND_TFVARS:-vind-helm.tfvars}
k8s_version=${VIND_K8S_VERSION:-} # e.g. v1.31.0; empty => vind default

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tf_dir="${repo_root}/tf"
kubeconfig="${tf_dir}/${name}-config"

driver=(--driver docker)

tf() {
  tofu -chdir="$tf_dir" "$@"
}

# Switches to the vind workspace until the script exits (also on failure or
# Ctrl-C), so the cluster-* targets' workspace stays selected afterwards.
enter_vind_workspace() {
  previous_workspace=$(tf workspace show)
  trap 'tf workspace select "$previous_workspace" >/dev/null' EXIT
  tf workspace select "$@" "$workspace" >/dev/null
}

export_kubeconfig() {
  vcluster connect "$name" "${driver[@]}" --print --background-proxy=false >"$kubeconfig"
}

cluster_exists() {
  vcluster list "${driver[@]}" --output json | jq -e --arg name "$name" 'any(.[]; .Name == $name)' >/dev/null
}

# Only ever create: `vcluster create --upgrade` on an existing cluster
# recreates its container, and the local-path volume data under /opt (not on
# a docker volume) is lost while the PVs remain - Prometheus then crash-loops
# on a root-owned empty dir. Change an existing cluster with vind-down first.
create_cluster() {
  local create=(vcluster create "$name" "${driver[@]}" --connect=false)
  [ -n "$k8s_version" ] && create+=(--set "controlPlane.distro.k8s.version=${k8s_version}")
  "${create[@]}"
}

case "${1:-up}" in
up)
  cluster_exists || create_cluster
  export_kubeconfig
  echo "vind kubeconfig -> $kubeconfig"
  enter_vind_workspace -or-create
  # External-cluster mode: single-pass apply (kind_cluster is count=0, so the
  # two-pass '-target=kind_cluster.default' dance in tf/Makefile is a no-op).
  # The providers read the kubeconfig from kubeconfig_path (tf/providers.tf).
  tf apply -var-file="$tfvars" -var kubeconfig_path="$kubeconfig" -auto-approve
  ;;
kubeconfig)
  export_kubeconfig
  echo "$kubeconfig"
  ;;
down)
  if grep -qw "$workspace" <<<"$(tf workspace list)"; then
    enter_vind_workspace
    (tf state list | cut -f1 -d'[' | sort -u | xargs -r tofu -chdir="$tf_dir" state rm) || true
  fi
  vcluster delete "$name" "${driver[@]}" || true
  rm -f "$kubeconfig"
  ;;
*)
  echo "usage: $0 {up|kubeconfig|down}" >&2
  exit 1
  ;;
esac
