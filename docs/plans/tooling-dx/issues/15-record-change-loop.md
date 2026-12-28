# 15 — Record the Change loop

Status: ready-for-agent — recording it is Main checkout only
Blocked by: none

**What to build:** a short recording of the primary goal, fast feedback: edit, commit,
`make gitea-push`, and Argo CD syncing the change within seconds.

It follows Ticket 11: a scripted session `assets/change-loop.sh`, a `make
record-change-loop` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.

- [ ] The session makes a small visible change, commits it, pushes it, and
      shows the app Synced at that commit with the elapsed time since the push.
- [ ] It leaves no commit behind on `main` and the Hub back on `main`.
- [ ] The `.cast` shows no secret, token or host-specific path.
- [ ] README shows the GIF with a caption, beside the step of "How it works" it
      illustrates; `docs/workflow.md` names the target in its loop.
