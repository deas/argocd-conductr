---
id: ARGO-103
title: 'workflow-docs 04: The Static checks and Promote loops, and the Operate toolbox'
status: done
assignee: []
created_date: '2027-01-01T12:12:11Z'
updated_date: '2027-01-01T12:12:22Z'
field_updated_at:
  content: '2027-01-01T12:12:22.037Z'
labels: []
milestone: m-14
dependencies:
  - ARGO-101
documentation:
  - docs/plans/workflow-docs/spec.md
type: task
ordinal: 103000
workflow_history:
  - at: '2027-01-01T12:12:11Z'
    status: done
  - at: '2027-01-01T12:12:21Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** the workflow doc covers the rest of the workflow.

- Static checks: the checks before a commit (format, lint, Gatekeeper,
  Prometheus rule tests, manifest validation, unit tests) — the one loop
  that does not need the Main checkout.
- Promote: Kargo setup and the two demos, linking to the Kargo promotion
  doc for the mechanics.
- Operate: a short toolbox (Argo CD admin login, sync off/on, firing
  alerts, deployed images), not a loop.
- One sentence leaves every other target to `make help`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Both loops follow the spec's shape; Operate is a list.
- [x] #2 Static checks matches what CI runs.
- [x] #3 The drift guard (01) passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:22Z

---

2026-12-21 — Done. Static checks lists the five Pull Request checks, the
unit tests and `tools/validate.sh` for the three envs the test workflow
validates. Writing it showed that no workflow ran the unit tests (so 01's
drift guard was not in CI); the Pull Request workflow now does (a78c298).
Promote: `kargo-setup` and the two demos, what they push, and links to the
Kargo promotion doc and ADR 0001. Operate: admin login, sync off/on,
alerts, images, then one sentence leaving the rest to `make`. The drift
guard passes.

---
<!-- COMMENTS:END -->
