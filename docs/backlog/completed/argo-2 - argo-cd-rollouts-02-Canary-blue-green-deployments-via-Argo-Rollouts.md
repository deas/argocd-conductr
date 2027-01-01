---
id: ARGO-2
title: 'argo-cd-rollouts 02: Canary / blue-green deployments via Argo Rollouts'
status: done
assignee: []
created_date: '2027-01-01T12:12:05Z'
updated_date: '2027-01-01T12:12:11Z'
field_updated_at:
  content: '2027-01-01T12:12:11.777Z'
labels: []
milestone: m-0
dependencies: []
documentation:
  - docs/plans/argo-cd-rollouts/spec.md
type: task
ordinal: 2000
workflow_history:
  - at: '2027-01-01T12:12:05Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Add canary / blue-green deployment strategies via Argo Rollouts.

Status before the conversion: done — canary checked live; blue-green is 05
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:11Z

---

2026-12-20 — Goal: `orders` becomes a canary `Rollout` in stage `test`. argo-rollouts
was taken off the Hub because nothing defined a Rollout; re-add its
`appName: argo-rollouts` element to `appset-infra-helm.yaml` in every env as
part of this Ticket.

2026-12-20 — Built: argo-rollouts (chart 2.44.1) is back in every flavor's
`appset-infra-helm.yaml`, Synced/Healthy on the Hub. Stage `test` adds a canary
`Rollout` (`simple-rollout`, 4 replicas, setWeight 25 → pause 30s → 50 →
pause 30s) that takes its pod template from `simple-deployment` via
`workloadRef`; the Deployment is patched to 0 replicas, so Argo CD and the
Rollout never fight over it. No traffic router: the canary share follows pod
counts behind `simple-service`, which keeps vind free of Gateway API (Gateway
routing is Ticket 04). Blue-green is not done: one strategy per Rollout, and
canary is the one asked for. Checked: `tools/validate.sh` (kind-helm, vind-helm),
kubeconform against the Rollout CRD schema, a server-side dry run of the
stage on the Hub, `make test`. Open: the live rollout in `orders-test` needs
Kargo on the Hub (`make kargo-setup`, with `GITHUB_USERNAME`/`GITHUB_PAT`) to
render the stage to the `rendered` branch.

2026-12-20 — kargo-setup postponed at the user's call; claim released. To finish:
run `make kargo-setup`, watch `simple-rollout` in `orders-test` step 25 → 50 →
100% to Healthy, then set done.

2026-12-20 — Checked live, via `git-server` 02 (Kargo on the Hub's Gitea):
the second promotion into `test` (APP_VERSION 5 → 6) ran all four canary
steps on `simple-rollout`: 25% (1 of 4 pods), 30s pause, 50%, 30s pause,
100%, then "Completed all 4 canary steps", Healthy. The first render of the
Rollout deploys at once (no canary on revision 1), as Argo Rollouts does.

---
<!-- COMMENTS:END -->
