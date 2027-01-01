---
id: ARGO-12
title: 'ci-testing 01: kind-based testing'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.891Z'
labels: []
milestone: m-3
dependencies: []
documentation:
  - docs/plans/ci-testing/spec.md
type: task
ordinal: 12000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`kind`-based testing.

Status before the conversion: wontfix — skipped for now; reopen to build the Hub in CI
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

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

---
<!-- COMMENTS:END -->
