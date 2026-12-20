# 05 — Clean up the root Makefile

Status: ready-for-agent
Blocked by: none

The Makefile is the front door (Ticket 01 is wontfix). Remove:

- the `[DEPRECATED]` existing-cluster install path
  (`argocd-helm-install-basic`, `argocd-olm-install-basic`,
  `argocd-apply-root`, and what only they use, e.g. `keys/bootstrap.yaml`);
- targets for components that are off the Hub (OCM/submariner, loki, …).

Update README and AGENTS.md to match. `make set-gitops-rev` must stop
rewriting `rendered-apps`' `revision: rendered` (its sed matches every
`revision:`).
