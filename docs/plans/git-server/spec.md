# Git server

The Hub reads its config from a git server the user picks: GitHub (the
default), the in-cluster Gitea (a Core Component, for the fast
edit-push-sync loop), or another server. Settled with the human on
2026-12-20; the decisions below are not open.

## Decisions

- **Scope: the whole Hub.** The root app, the infra ApplicationSets and
  `rendered-apps` all read from the chosen server. Kargo moves with them, and
  so does the workload cluster's Gate.
- **The URL rewrite never reaches GitHub.** `envs/*` keep the GitHub URL in
  the checkout and on GitHub. A make target pushes the current branch to the
  chosen server through a temporary clone in which `make set-gitops-repo`
  rewrote the URLs; that rewrite commit exists only on that server (force
  pushed each time). The user runs that target instead of `git push`.
- **Start, then switch.** Argo CD deploys Gitea, so the Hub cannot start from
  it. `make cluster-up` starts from GitHub, or from an external server set in
  tfvars; a make target then points the root app at the chosen server once.
  That one patch is a bootstrap step, like the root app itself. `make
  cluster-down` resets the choice.
- **Kargo moves with it.** Its warehouses, stages and git credentials follow
  the switch, so promotions write `rendered` and `stage/*` on the chosen
  server. Gitea uses the chart's admin login (a local throwaway), not
  `GITHUB_PAT`.
- **The workload cluster reaches Gitea through the Hub's Gateway.** An
  HTTPRoute on the `hub` Gateway (an IP on the `kind` Docker network) exposes
  Gitea to the workload cluster, which reads `stage/cluster-prod` from there.
  vind has no Gateway, so on vind only the single-cluster part works; it must
  not need a Gateway for the rest.

## Tickets

- 01 — the Hub reads its config from Gitea or another server
- 02 — Kargo promotes into the chosen server (blocked by 01)
- 03 — the workload cluster reads its Gate from Gitea via the Gateway
  (blocked by 02)
