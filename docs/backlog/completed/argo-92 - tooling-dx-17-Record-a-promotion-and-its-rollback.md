---
id: ARGO-92
title: 'tooling-dx 17: Record a promotion and its rollback'
status: done
assignee: []
created_date: '2027-01-01T12:12:10Z'
updated_date: '2027-01-01T12:12:20Z'
field_updated_at:
  content: '2027-01-01T12:12:20.546Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 92000
workflow_history:
  - at: '2027-01-01T12:12:10Z'
    status: done
  - at: '2027-01-01T12:12:20Z'
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a recording of the way to production: `make kargo-cluster-demo`
moves the Gate, the Workload Cluster follows, and the rollback brings the
version before back. Kargo is a Trial; the caption says so.

It follows Ticket 11: a scripted session `assets/promotion.sh`, a `make
record-promotion` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 It needs a Hub, the Workload Cluster, `make kargo-connect` and `make kargo-setup`, and refuses with a clear message when one is missing.
- [x] #2 The demo commits a version bump to `main`: decide in the Ticket whether that commit stays, as it does for the demo today.
- [x] #3 The `.cast` shows no secret, token or host-specific path.
- [x] #4 README shows the GIF with a caption, beside the step of "How it works" it illustrates; `docs/workflow.md` names the target in its loop.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:20Z

---

2026-12-28 — Decided with the human: the demo runs from a temporary clone, so
its version bump stays out of the checkout's `main`. Recorded on the Main
checkout's Hub and a freshly recreated Workload Cluster: `orders` 17 -> 18 on
`cluster-prod` and back to 17, 84 s in all, played at 2x, about 170 KB. The
Freight to roll back to was promoted once by hand before it. A failed session
now prints what it recorded, so its refusal is readable.

---
<!-- COMMENTS:END -->
