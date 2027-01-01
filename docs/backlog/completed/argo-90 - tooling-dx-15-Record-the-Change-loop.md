---
id: ARGO-90
title: 'tooling-dx 15: Record the Change loop'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:20Z'
field_updated_at:
  content: '2027-01-01T12:12:20.290Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 90000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
  - at: '2027-01-01T12:12:20Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a short recording of the primary goal, fast feedback: edit, commit,
`make gitea-push`, and Argo CD syncing the change within seconds.

It follows Ticket 11: a scripted session `assets/change-loop.sh`, a `make
record-change-loop` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The session makes a small visible change, commits it, pushes it, and shows the app Synced at that commit with the elapsed time since the push.
- [x] #2 It leaves no commit behind on `main` and the Hub back on `main`.
- [x] #3 The `.cast` shows no secret, token or host-specific path.
- [x] #4 README shows the GIF with a caption, beside the step of "How it works" it illustrates; `docs/workflow.md` names the target in its loop.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:20Z

---

2026-12-28 — Recorded on the Main checkout's Hub: `orders` from 4 to 5
replicas, Synced, Healthy and 5/5 pods ready 9 s after the push; 77 s in all,
played at 2x, about 120 KB. The session fails unless `orders` is synced at the
commit on Gitea's `main`. The clock starts when `make gitea-push` returns; the
Sync Rehearsal before it took about 25 s. Afterwards the Hub was back on
HEAD with 4 replicas, the Baseline met. What the sessions share is in
`assets/recording-lib.sh`, `tools/record-session` and `tools/record-from-clone`, for 16 and 17.

---
<!-- COMMENTS:END -->
