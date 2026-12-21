# 05 — Kargo's `test` stage turns Unhealthy after each promotion to `prod`

Status: done
Blocked by: none

**What to build:** after a promotion to `prod`, Kargo's `test` stage stays
Healthy.

Today every promotion commits its render onto the shared `rendered` branch,
and the `orders-<stage>` Applications track that branch's head. The `prod`
render is a newer commit, so `orders-test` syncs to it (its own manifest is
unchanged), and Kargo's health check for `test` reports "does not match the
desired revision" until the next promotion into `test`. Seen live on
2026-12-20 (`git-server` 02); it does not depend on the git server.

- [x] Promote a Freight test → prod: `test` and `prod` both stay Healthy.
- [x] The Hub's Baseline still passes; vind still validates.

## Comments

2026-12-20 — Options to weigh: one branch per stage (e.g. `rendered/test`,
`rendered/prod`, which changes `rendered-apps` on every flavor, vind
included), or making the health check follow the stage's own path.

2026-12-20 — Done, without new branches: the promotion's `argocd-update`
pins `orders-<stage>` to its own render commit (`updateTargetRevision`), and
`rendered-apps` (all three flavors) ignores `targetRevision` drift, so a
`prod` render on the shared branch no longer moves `orders-test`. Verified
live on the Hub: `make kargo-demo` (APP_VERSION 8) test → prod, then both
stages Healthy, each app pinned to its own commit, the pins kept through an
ApplicationSet reconcile; re-promoting the same Freight (git-commit
Skipped) stays Healthy too. Baseline passes; `tools/validate.sh` passes
for every env, vind included.
