# 03 — CI rehearses every Env; kubeconform retires

Status: done — CI not yet seen passing (needs a push)
Blocked by: 02

Spec: [sync-rehearsal](../spec.md). Worktree-safe.

**What to build:** CI runs the Sync Rehearsal for kind-helm, kind-olm,
vind-helm and workload in place of kubeconform, in one change so no gap
opens.

- [x] The `test` workflow rehearses all four Envs; a failure fails the job.
- [x] kubeconform, the CRD catalog URL and `-ignore-missing-schemas` are
      gone from `validate.sh` and `.tool-versions`; `validate.sh` only
      renders (renamed if that reads better, with every caller and doc
      updated).
- [x] `docs/workflow.md` (Static checks), AGENTS.md (what a worktree runs) and
      README name the Rehearsal instead of kubeconform, in the same commit.
- [ ] CI passes on the change.

2026-12-22 — `tools/validate.sh` is now `tools/render-env.sh <env> <dir>`:
it only renders, and the render directory is required. kubeconform left
`.tool-versions`, the script and the old `.github/actions/tools` (unused
but by this workflow, removed). The `test` workflow runs `make rehearsal`
per Env in a matrix; both workflows' mise moved from 2024.10.0 to
2026.12.14, which the `github:` envtest pin needs. Open Tickets' acceptance
criteria name `make rehearsal` now. All four Envs pass locally; CI passing
is the last box.
