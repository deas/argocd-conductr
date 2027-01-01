---
id: ARGO-83
title: 'tooling-dx 08: Tidy the OpenTofu module'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.543Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 83000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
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
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

2026-12-20 — Triaged and done, item by item:

- **cilium lookup**: kept (one pin, two consumers), but no longer silent.
  It was wrapped in `try(…, null)`, so an appset reshuffle quietly gave a
  kindnet cluster; now a set `cilium_appset_path` without a cilium element
  fails the plan. The values also read what Argo CD syncs (`values.yaml` +
  the `envs/kind` class overlay) instead of `envs/<argo_env>`, so the
  `envs/kind-helm` mirror ("keep in sync!") is gone, and `kind-olm`, which
  had no such file and bootstrapped cilium with chart defaults, gets the
  real values. `var.cilium_name` (never overridden) went.
- **Naming**: the `version_env` and `kind_cluster_name` locals only echoed
  their variables and are gone; `argo_env` is non-nullable and described
  as the bootstrap flavor; the merged local is `bootstrap_manifests`, and
  `var.bootstrap_path` defaults to `[]`.
- **Kubeconfig env vars**: every provider reads `var.kubeconfig_path`
  itself; `tools/vind.sh` passes it with `-var` instead of exporting
  `KUBECONFIG` and `KUBE_CONFIG_PATH`. The unused `kbst/kustomization`
  comments went. Checked by `tofu console` only: vind was not brought up.
- **OLM release**: wontfix. One chart at one version; a module adds a file
  to read and nothing to reuse.
- **Cluster name**: the default went; `terraform-batman.tfvars` (kind-olm),
  which relied on it, now names `argocd-conductr` itself.
- **`tf/examples/generic`**: removed with the `show-connections` target.
  It was the OCM spoke (parked) and the module's only caller.
- **`argocd-update-nodeport`**: still needed. The kind-olm ArgoCD CR cannot
  pin the NodePort that its fixed host mapping (31080 → 11080) points at;
  host-port publishing covers only the helm flavor.

Hub: `tofu plan` shows the same Argo CD diff as before the change; cilium
shows a values-text change only (the overlay and the removed mirror
decode to the same values). Not applied: Argo CD owns cilium after
bootstrap.

2026-12-20 — Follow-up: the OCM/submariner code is gone from `tf/` (the
broker and bootstrap-secret data sources, the linked submariner release and
its `linked` providers, their variables, the `broker` output and the three
scripts behind them; `export_submariner_broker_secret` defaulted to `true`,
so every tfvars had to switch off a 300s wait). The `external` and `http`
provider requirements went with them. The node's `submariner.io/gateway`
label stays: changing `kind_config` replaces the cluster. Also gone: the
Google module-template preamble and `docker-*` targets of `tf/Makefile`, and
the inputs table they generated (stale; `variables.tf` describes each
input). Hub plan unchanged.

---
<!-- COMMENTS:END -->
