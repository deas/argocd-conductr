# 05 — Kargo's `test` stage turns Unhealthy after each promotion to `prod`

Status: ready-for-agent
Blocked by: none

**What to build:** after a promotion to `prod`, Kargo's `test` stage stays
Healthy.

Today every promotion commits its render onto the shared `rendered` branch,
and the `orders-<stage>` Applications track that branch's head. The `prod`
render is a newer commit, so `orders-test` syncs to it (its own manifest is
unchanged), and Kargo's health check for `test` reports "does not match the
desired revision" until the next promotion into `test`. Seen live on
2026-12-20 (`git-server` 02); it does not depend on the git server.

- [ ] Promote a Freight test → prod: `test` and `prod` both stay Healthy.
- [ ] The Hub's Baseline still passes; vind still validates.

## Comments

2026-12-20 — Options to weigh: one branch per stage (e.g. `rendered/test`,
`rendered/prod`, which changes `rendered-apps` on every flavor, vind
included), or making the health check follow the stage's own path.
