---
id: ARGO-80
title: 'tooling-dx 05: Clean up the root Makefile'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.292Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 80000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The Makefile is the front door (Ticket 01 is wontfix). Remove:

- the `[DEPRECATED]` existing-cluster install path
  (`argocd-helm-install-basic`, `argocd-olm-install-basic`,
  `argocd-apply-root`, and what only they use, e.g. `keys/bootstrap.yaml`);
- targets for components that are off the Hub (OCM/submariner, loki, …).

Update README and AGENTS.md to match. `make set-gitops-rev` must stop
rewriting `rendered-apps`' `revision: rendered` (its sed matches every
`revision:`).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

- 2026-12-20 — Done. Removed the `[DEPRECATED]` existing-cluster path
  (`argocd-install-basic-common`, `argocd-helm-install-basic`,
  `argocd-olm-install-basic`, `argocd-apply-root`, `olmv0-install`,
  `olmv1-install`), the off-Hub `get-mon-webhook-logs`, commented-out
  targets, the variables only they used (`ENV`, `ARGO_ENV`, `OPERATORS_NS`,
  `GPG_KEY`, `BOOTSTRAP_*`) and the files only they used
  (`tools/wait-for-k8s.sh`, the operators chart's
  `bootstrap-override-operatorhub-values.yaml`). Kept what tofu still reads
  (`apps/infra/argo-cd/bootstrap-override-values.yaml`, `tf/values-olm.yaml`,
  `sample-key.txt`). `show-alerts` no longer asks for a TTY.
- `set-gitops-rev` was worse than reported: besides `rendered` it rewrote
  cert-manager's `"v1.22.0"` chart pin and the Workload Cluster's
  `stage/cluster-prod`. It now replaces only the tracked branch (read from
  `envs/kind-helm/app-root.yaml`); verified with a throwaway revision
  (only `wip` lines changed) and a clean round trip back to `wip`.

---
<!-- COMMENTS:END -->
