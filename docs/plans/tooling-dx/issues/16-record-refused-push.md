# 16 — Record a push the Sync Rehearsal refuses

Status: done
Blocked by: none

**What to build:** a short recording of failing early: `make gitea-push` refuses a
commit that would not sync, and names the app and object.

It follows Ticket 11: a scripted session `assets/refused-push.sh`, a `make
record-refused-push` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.

- [x] The session commits a manifest the API server rejects, and `make
      gitea-push` fails with the Sync Rehearsal's report.
- [x] It shows that the Hub's Gitea did not move.
- [x] It leaves no commit behind on `main`.
- [x] The `.cast` shows no secret, token or host-specific path.
- [x] README shows the GIF with a caption, beside the step of "How it works" it
      illustrates; `docs/workflow.md` names the target in its loop.

## Comments

2026-12-28 — Recorded on the Main checkout's Hub: `replicas: "5"` in the
`orders` Rollout, which `kubectl kustomize` accepts and the Sync Rehearsal
refuses with "expected numeric (int or float), got string". 61 s, played at
2x, about 90 KB. The session fails if the push is not refused or if Gitea's
`main` moved.
