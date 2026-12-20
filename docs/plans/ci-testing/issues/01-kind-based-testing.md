# 01 — kind-based testing

Status: needs-info — needs the sealing key as a repository secret
Blocked by: none

`kind`-based testing.

## Comments

2026-12-20 — A Hub in GitHub Actions (`make cluster-up` on a runner, then the Baseline
check from Ticket 02) needs `secret-sealed-secrets.yaml` as an Actions
secret. Decide whether that key may live in GitHub. The `e2e.yaml` stub (a
Flux-era leftover that ran nothing) was deleted; recreate it here.
