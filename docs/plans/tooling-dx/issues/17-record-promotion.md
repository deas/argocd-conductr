# 17 — Record a promotion and its rollback

Status: done
Blocked by: none

**What to build:** a recording of the way to production: `make kargo-cluster-demo`
moves the Gate, the Workload Cluster follows, and the rollback brings the
version before back. Kargo is a Trial; the caption says so.

It follows Ticket 11: a scripted session `assets/promotion.sh`, a `make
record-promotion` target, the `.cast` and its GIF (`make render-recordings`)
checked in, one constant speed with the real time in the caption, and an
allowlist where a command prints more than its progress.

- [x] It needs a Hub, the Workload Cluster, `make kargo-connect` and `make
      kargo-setup`, and refuses with a clear message when one is missing.
- [x] The demo commits a version bump to `main`: decide in the Ticket whether
      that commit stays, as it does for the demo today.
- [x] The `.cast` shows no secret, token or host-specific path.
- [x] README shows the GIF with a caption, beside the step of "How it works" it
      illustrates; `docs/workflow.md` names the target in its loop.

## Comments

2026-12-28 — Decided with the human: the demo runs from a temporary clone, so
its version bump stays out of the checkout's `main`. Recorded on the Main
checkout's Hub and a freshly recreated Workload Cluster: `orders` 17 -> 18 on
`cluster-prod` and back to 17, 84 s in all, played at 2x, about 170 KB. The
Freight to roll back to was promoted once by hand before it. A failed session
now prints what it recorded, so its refusal is readable.
