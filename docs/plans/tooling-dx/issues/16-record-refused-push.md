# 16 — Record a push the Sync Rehearsal refuses

Status: ready-for-agent — recording it is Main checkout only
Blocked by: none

**What to build:** a short recording of failing early: `make gitea-push` refuses a
commit that would not sync, and names the app and object.

It follows Ticket 11: a scripted session `assets/refused-push.sh`, a `make
record-refused-push` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.

- [ ] The session commits a manifest the API server rejects, and `make
      gitea-push` fails with the Sync Rehearsal's report.
- [ ] It shows that the Hub's Gitea did not move.
- [ ] It leaves no commit behind on `main`.
- [ ] The `.cast` shows no secret, token or host-specific path.
- [ ] README shows the GIF with a caption, beside the step of "How it works" it
      illustrates; `docs/workflow.md` names the target in its loop.
