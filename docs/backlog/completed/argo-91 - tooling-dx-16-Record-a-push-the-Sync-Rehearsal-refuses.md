---
id: ARGO-91
title: 'tooling-dx 16: Record a push the Sync Rehearsal refuses'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:20Z'
field_updated_at:
  content: '2027-01-01T12:12:20.419Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 91000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
  - at: '2027-01-01T12:12:20Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a short recording of failing early: `make gitea-push` refuses a
commit that would not sync, and names the app and object.

It follows Ticket 11: a scripted session `assets/refused-push.sh`, a `make
record-refused-push` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The session commits a manifest the API server rejects, and `make gitea-push` fails with the Sync Rehearsal's report.
- [x] #2 It shows that the Hub's Gitea did not move.
- [x] #3 It leaves no commit behind on `main`.
- [x] #4 The `.cast` shows no secret, token or host-specific path.
- [x] #5 README shows the GIF with a caption, beside the step of "How it works" it illustrates; `docs/workflow.md` names the target in its loop.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:20Z

---

2026-12-28 — Recorded on the Main checkout's Hub: `replicas: "5"` in the
`orders` Rollout, which `kubectl kustomize` accepts and the Sync Rehearsal
refuses with "expected numeric (int or float), got string". 61 s, played at
2x, about 90 KB. The session fails if the push is not refused or if Gitea's
`main` moved.

---
<!-- COMMENTS:END -->
