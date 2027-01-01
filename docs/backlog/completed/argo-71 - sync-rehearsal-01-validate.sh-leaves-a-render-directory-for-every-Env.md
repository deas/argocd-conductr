---
id: ARGO-71
title: 'sync-rehearsal 01: validate.sh leaves a render directory, for every Env'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.549Z'
labels: []
milestone: m-11
dependencies: []
documentation:
  - docs/plans/sync-rehearsal/spec.md
type: task
ordinal: 71000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [sync-rehearsal](../../plans/sync-rehearsal/spec.md). Worktree-safe.

**What to build:** `tools/validate.sh` can leave what it renders in a
directory the caller names: one render per Argo CD app, beside that app's
sync options (at least `CreateNamespace`, `ServerSideApply`) and its
destination namespace. Its coverage grows to every source an Env syncs,
rendered from the working tree.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Given an output directory, `validate.sh <env>` writes one render per app plus its sync options and destination namespace there; without one, it behaves as today (temp directory, removed on exit).
- [x] #2 `rendered-apps` is covered: each `<app>-<stage>` is rendered from `apps/apps/<app>/stages/<stage>` in the working tree, not from the `rendered` branch.
- [x] #3 The `workload` Env is covered: its plain Applications (argo-cd, the Kargo shard, `orders` from `apps/apps/orders/envs/kind` in the working tree, not `stage/cluster-prod`).
- [x] #4 kubeconform still passes for all four Envs on the wider coverage, and CI runs it for `workload` too.
- [x] #5 The render format is documented in one place, for the Rehearsal and auth-security 02's policy check to read.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-22 — Done: `tools/validate.sh [env [render-dir]]` writes
`<render-dir>/<app>/manifests.yaml` and `app.json` (`name`, destination
`namespace`, `syncOptions`); the format is in the script's header. Every
app is rendered from the working tree: the root (a directory source over
the env), the plain Applications (charts with `valueFiles` and
`valuesObject`, or paths), the infra appset elements and one
`<app>-<stage>` per Rendered Config. The Hub's argo-cd render now carries
its inline `valuesObject` (the HTTPRoute), which the old script dropped.
kubeconform passes for kind-helm (25 apps), kind-olm (26), vind-helm (18)
and workload (4); CI's test workflow runs all four.

---
<!-- COMMENTS:END -->
