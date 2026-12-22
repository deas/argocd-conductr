# 11 — Refresh the asciinema demo

Status: ready-for-agent — recording it is Main checkout only (a cold Hub rebuild)
Blocked by: none

**What to build:** the README demo (`assets/demo.gif`, in the collapsed
"Demo using opentofu bootstrapping a single node kind cluster…" section)
shows today's way of bringing up the Hub, and can be re-recorded without
reconstructing how it was made.

The GIF was last changed on 2025-01-13 (`08464be`, when LitmusChaos came
in). Since then the front door moved to the root Makefile (`make
cluster-up`, which drives `tf/`), the Hub gained its in-cluster Gitea, the
Baseline check (`make test`) and Kargo, and OCM and Litmus left the Hub. No
asciinema source (`.cast`) is checked in, so the recording cannot be
replayed or re-rendered.

- [ ] A scripted recording (the commands it types, checked in under
      `assets/`, plus a `make` target documented with `##`) records a cold
      Hub bring-up with asciinema: `make cluster-up`, the workloads reaching
      their desired state, and `make test` passing the Baseline.
- [ ] The `.cast` is checked in beside the GIF; the GIF is rendered from it
      (e.g. `agg`, pinned through mise) and stays small enough for the
      README (today's is ~2 MB).
- [ ] The recording shows no secret, token or host-specific path; the
      Argo CD URL's host port is fine.
- [ ] README's summary line describes what the new recording shows.
- [ ] `docs/workflow.md` names the new target in the loop it belongs to,
      in the same commit.
