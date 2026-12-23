# 05 — Nightly cold rebuild (on trial)

Status: ready-for-agent — building it is worktree work; installing and proving it is a human's, in the Main checkout
Blocked by: none

Spec: [sync-rehearsal](../spec.md).

**What to build:** a `systemd --user` timer rebuilds the Hub cold at 03:00
and runs the Baseline check, so runtime breaks surface within a day of
their commit, with nobody waiting on a rebuild. On trial: kept or dropped
after two weeks of nights.

- [ ] The service and timer units live in `tools/`; `make nightly-install`
      installs and enables them for the Main checkout (03:00 local,
      `Persistent=false`).
- [ ] The job runs only when the Main checkout is clean and on `wip`;
      otherwise it records `skipped` with the reason and touches nothing.
- [ ] It runs `make cluster-down`, `make cluster-up`, `make test`, from the
      Main checkout (state, `tf/terraform.tfvars` and the sealed key never
      leave it).
- [ ] It writes a one-line verdict — pass, fail (with the Baseline's
      report kept beside it), or skipped — with date and commit to a
      gitignored file.
- [ ] `make nightly-status` prints the last verdict; `make cluster-up` and
      `make test` print a one-line warning when the last night failed or
      was skipped.
- [ ] `docs/workflow.md` and AGENTS.md (Main checkout only, never from a
      worktree) name the new targets in the same commit.
- [ ] Review point: after two weeks of nights, a comment here lists the
      verdicts and what they caught; a human keeps or drops it.
