# 04 — make gitea-push is gated on the Rehearsal

Status: ready-for-agent
Blocked by: 02

Spec: [sync-rehearsal](../spec.md). Buildable in a Lane; proving it pushes
to the Hub's Gitea, which only the Main checkout does.

**What to build:** `make gitea-push` refuses to push when the Sync
Rehearsal of the Hub's Env (`ARGO_HELM_ENV`) fails. `REHEARSAL=skip`
overrides it and says so loudly.

- [ ] A failing Rehearsal stops the push before anything reaches Gitea,
      with the Rehearsal's report.
- [ ] `REHEARSAL=skip make gitea-push` pushes and prints that the
      Rehearsal was skipped.
- [ ] `make cluster-up`'s own push (via `gitea-hub`) is gated the same way.
- [ ] `docs/workflow.md`'s Change loop reads commit → Rehearsal →
      `gitea-push` → `make test`; AGENTS.md lists the Rehearsal among what a
      Lane runs.
- [ ] Proven in the Main checkout: a breaking commit is refused, the
      override pushes it, the revert passes.
