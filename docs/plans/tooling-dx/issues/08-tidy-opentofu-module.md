# 08 — Tidy the OpenTofu module

Status: needs-triage
Blocked by: none

Collected from the `TODO` tags removed from `tf/` (Ticket 04). Each is a
small clean-up of the cluster-lifecycle engine; none affects the Baseline.

- **cilium lookup** (`tf/main.tf` locals, `var.cilium_appset_path`): tofu
  parses the hub's appset YAML to find cilium's version and values, so tofu
  and Argo CD agree. It works but is brittle; decide whether to keep it or
  derive it more simply.
- **Naming**: the `bootstrap_path` variable and local of the same name, and
  the `version_env` local, are confusing.
- **Kubeconfig env vars**: the kind, kubernetes/helm and kubectl providers
  read different env vars (`KUBE_CONFIG_PATH` vs `KUBECONFIG`);
  `tools/vind.sh` exports both. A single provider set (or the commented
  `kbst/kustomization` provider in `tf/versions.tf`) could remove that.
- **OLM release**: the `helm_release.olm` could be a module with defaults.
- **Cluster name**: `var.cluster_name` defaults to `argocd-conductr`; the
  tfvars set the real names. Decide whether the default should go.
- **`tf/examples/generic`**: its bootstrap reads `../apps`, so changes can
  only be validated by building a cluster.
- **`make -C tf argocd-update-nodeport`**: patches a fixed NodePort because
  the ArgoCD CR (kind-olm) cannot set one; check whether the host-port
  publishing (`tools/host-port`) made it obsolete.
