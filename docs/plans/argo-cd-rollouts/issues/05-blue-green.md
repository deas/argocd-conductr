# 05 — Blue-green deployments via Argo Rollouts

Status: ready-for-human — tbd
Blocked by: none

**What to build:** an `orders` stage that rolls out blue-green: the new
version comes up beside the old one, behind a preview Service, and traffic
switches over in one step once it is promoted.

Split out of 02, which built the canary only. A Rollout has one strategy, so
blue-green needs its own Rollout, e.g. in a different stage than `test`.
Which stage, and whether to build this at all, is to be decided. Until then
`orders` stays canary-only.

- [ ] A human has decided whether to build this, and in which stage.
