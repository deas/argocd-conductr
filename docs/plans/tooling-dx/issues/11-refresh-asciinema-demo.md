# 11 — Refresh the asciinema demo

Status: done
Blocked by: none

**What to build:** the README demo shows today's way of bringing up the Hub,
and can be re-recorded without reconstructing how it was made.

The old GIF (`assets/demo.gif`) was last changed on 2025-01-13 (`08464be`),
before the root Makefile was the front door and before Gitea, the Baseline
check and Kargo. It had no `.cast`, so it could not be re-rendered.

**Decided with the human, 2026-12-28:** one terminal, three acts (`make
cluster-up`, the app list settling, `make test`); about 60 seconds at one
constant speed, with a real elapsed clock on screen and the speed and
conditions in the caption; recorded with warm registry caches; recording
refuses while a Hub exists. Tickets 15, 16 and 17 record the other stories
the same way.

- [x] A scripted session (`assets/bring-up.sh`) and `make record-bring-up`
      record a cold Hub bring-up up to `make test` passing the Baseline.
- [x] `assets/bring-up.cast` is checked in beside the GIF; `make
      render-recordings` renders it with `agg`, pinned through mise, as is
      `asciinema`.
- [x] The recording shows no secret, token or host-specific path; the
      Argo CD URL's host port is fine.
- [x] README's summary line and caption describe the recording.
- [x] `docs/workflow.md` names the new targets in Bring up.

## Comments

2026-12-28 — Recorded on the Main checkout: 331 s, the Baseline met at 05:26,
played at 6x, 57 s and about 230 KB. An unrecorded bring-up before it proved
the registry caches (all four served the node's pulls, containerd 2.3.4). The
app list's columns were widened by two spaces in the `.cast` after recording;
nothing else in it was edited. `make cluster-up` turned out to print the
cluster's private key: Ticket 18.
