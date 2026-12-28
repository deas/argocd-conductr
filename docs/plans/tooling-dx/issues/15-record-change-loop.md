# 15 — Record the Change loop

Status: done
Blocked by: none

**What to build:** a short recording of the primary goal, fast feedback: edit, commit,
`make gitea-push`, and Argo CD syncing the change within seconds.

It follows Ticket 11: a scripted session `assets/change-loop.sh`, a `make
record-change-loop` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.

- [x] The session makes a small visible change, commits it, pushes it, and
      shows the app Synced at that commit with the elapsed time since the push.
- [x] It leaves no commit behind on `main` and the Hub back on `main`.
- [x] The `.cast` shows no secret, token or host-specific path.
- [x] README shows the GIF with a caption, beside the step of "How it works" it
      illustrates; `docs/workflow.md` names the target in its loop.

## Comments

2026-12-28 — Recorded on the Main checkout's Hub: `orders` from 4 to 5
replicas, Synced, Healthy and 5/5 pods ready 9 s after the push; 77 s in all,
played at 2x, about 120 KB. The session fails unless `orders` is synced at the
commit on Gitea's `main`. The clock starts when `make gitea-push` returns; the
Sync Rehearsal before it took about 25 s. Afterwards the Hub was back on
HEAD with 4 replicas, the Baseline met. What the sessions share is in
`assets/recording-lib.sh`, `tools/record-session` and `tools/record-from-clone`, for 16 and 17.
