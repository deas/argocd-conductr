# 04 — The Static checks and Promote loops, and the Operate toolbox

Status: claimed @claude
Blocked by: 02

**What to build:** the workflow doc covers the rest of the workflow.

- Static checks: the checks before a commit (format, lint, Gatekeeper,
  Prometheus rule tests, manifest validation, unit tests) — the one loop
  that does not need the Main checkout.
- Promote: Kargo setup and the two demos, linking to the Kargo promotion
  doc for the mechanics.
- Operate: a short toolbox (Argo CD admin login, sync off/on, firing
  alerts, deployed images), not a loop.
- One sentence leaves every other target to `make help`.

- [ ] Both loops follow the spec's shape; Operate is a list.
- [ ] Static checks matches what CI runs.
- [ ] The drift guard (01) passes.
