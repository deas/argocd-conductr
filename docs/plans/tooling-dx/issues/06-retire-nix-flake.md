# 06 — Retire the nix flake

Status: done
Blocked by: none

mise is the single tool manager (Ticket 02 is wontfix). Add what the flake
still uniquely provides to `.tool-versions` (at least `argocd`;
`kustomize-sops` only if a ksops generator is in use - the one in
`apps/infra/private` is commented out; `argocd-autopilot` is not needed,
`experiments` 03 is wontfix), then remove `flake.nix`, `flake.lock` and
`envrc.sample` and their mentions in README and AGENTS.md.

## Comments

- 2026-12-20 — Done. `argocd` 3.6.6 (the Hub's server version) is pinned in
  `.tool-versions`; `kustomize-sops` is not, since the ksops generator in
  `apps/infra/private` stays commented out; `argocd-autopilot` is dropped.
  Removed `flake.nix`, `flake.lock`, the all-commented nix-direnv `.envrc`
  and the `.devenv/` ignore. `envrc.sample` stays: it is the SOPS/age
  environment sample, not nix.
