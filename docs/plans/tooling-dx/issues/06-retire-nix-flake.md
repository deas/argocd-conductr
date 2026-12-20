# 06 — Retire the nix flake

Status: ready-for-agent
Blocked by: none

mise is the single tool manager (Ticket 02 is wontfix). Add what the flake
still uniquely provides to `.tool-versions` (at least `argocd`;
`kustomize-sops` only if a ksops generator is in use - the one in
`apps/infra/private` is commented out; `argocd-autopilot` is not needed,
`experiments` 03 is wontfix), then remove `flake.nix`, `flake.lock` and
`envrc.sample` and their mentions in README and AGENTS.md.
