---
id: ARGO-81
title: 'tooling-dx 06: Retire the nix flake'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.354Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 81000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
mise is the single tool manager (Ticket 02 is wontfix). Add what the flake
still uniquely provides to `.tool-versions` (at least `argocd`;
`kustomize-sops` only if a ksops generator is in use - the one in
`apps/infra/private` is commented out; `argocd-autopilot` is not needed,
`trials` 03 is wontfix), then remove `flake.nix`, `flake.lock` and
`envrc.sample` and their mentions in README and AGENTS.md.
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

- 2026-12-20 — Done. `argocd` 3.6.6 (the Hub's server version) is pinned in
  `.tool-versions`; `kustomize-sops` is not, since the ksops generator in
  `apps/infra/private` stays commented out; `argocd-autopilot` is dropped.
  Removed `flake.nix`, `flake.lock`, the all-commented nix-direnv `.envrc`
  and the `.devenv/` ignore. `envrc.sample` stays: it is the SOPS/age
  environment sample, not nix.

---
<!-- COMMENTS:END -->
