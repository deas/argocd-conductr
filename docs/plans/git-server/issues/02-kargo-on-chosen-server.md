# 02 — Kargo promotes into the chosen server

Status: ready-for-agent
Blocked by: 01

**What to build:** with the Hub on Gitea, Kargo's per-app promotion writes
the Rendered Configs into Gitea, and the Hub syncs them from there.

- `make kargo-setup` takes the chosen server: the repo URLs in
  `assets/kargo/manifest-kargo.yaml` and the git credentials follow it.
  Gitea uses the chart's admin login (a local throwaway); GitHub still
  needs `GITHUB_USERNAME`/`GITHUB_PAT`.

- [ ] On Gitea, promoting `orders` test → prod writes `rendered` on Gitea,
      and `orders-test`/`orders-prod` sync from it.
- [ ] On GitHub, `make kargo-setup` behaves as before.
- [ ] docs/kargo-promotion.md covers both servers.

## Comments

2026-12-20 — The live check of `argo-cd-rollouts` 02 (the canary Rollout in
stage `test`) needs a Kargo promotion; it can be done here.
