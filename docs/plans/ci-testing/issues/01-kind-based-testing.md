# 01 — kind-based testing

Status: wontfix — skipped for now; reopen to build the Hub in CI
Blocked by: none

`kind`-based testing.

## Comments

2026-12-20 — A Hub in GitHub Actions (`make cluster-up` on a runner, then the Baseline
check from Ticket 02) needs `secret-sealed-secrets.yaml` as an Actions
secret. Decide whether that key may live in GitHub. The `e2e.yaml` stub (a
Flux-era leftover that ran nothing) was deleted; recreate it here.

2026-12-20 — Skipped for now, at the user's call. The sealing-key question
stays open; reopen this Ticket to bring a kind Hub into CI.

2026-12-22 — Stays `wontfix`. Its goal is covered locally without the sealed
key in GitHub: the Sync Rehearsal runs in CI for every Env (sync-rehearsal
02, 03) and a nightly cold rebuild runs the Baseline check in the Main
checkout (sync-rehearsal 05).

2026-12-22 — tooling-dx 13 drops the need for `secret-sealed-secrets.yaml`
as an Actions secret: a fresh clone reaches the Baseline with no key.
