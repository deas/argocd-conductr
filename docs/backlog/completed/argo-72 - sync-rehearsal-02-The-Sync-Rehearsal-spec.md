---
id: ARGO-72
title: 'sync-rehearsal 02: The Sync Rehearsal spec'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:18Z'
field_updated_at:
  content: '2027-01-01T12:12:18.676Z'
labels: []
milestone: m-11
dependencies:
  - ARGO-71
documentation:
  - docs/plans/sync-rehearsal/spec.md
type: task
ordinal: 72000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:18Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [sync-rehearsal](../../plans/sync-rehearsal/spec.md). Worktree-safe.

**What to build:** a Ginkgo spec in `test/`, label `rehearsal`, that for one
Env (`REHEARSAL_ENV`, default `kind-helm`) renders through `validate.sh`
(Ticket 01), starts a throwaway envtest API server, applies the render the
way Argo CD would sync it from scratch, and fails naming every app and object
the API server refuses.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The envtest binaries (kube-apiserver, etcd) are pinned through mise at the Kubernetes version `validate.sh` targets; nothing outside mise is installed.
- [x] #2 Apply order: every rendered CRD (waiting until established), then a namespace for each app with `CreateNamespace=true`, then each app's objects by server-side apply with `fieldValidation=Strict`.
- [x] #3 Each Env has a checked-in runtime-CRD list: group/kind plus the reason it is registered at runtime. A CR whose CRD is in no render and not on the list fails; a CR covered by the list is reported "not checked"; a list entry no CR uses fails.
- [x] #4 Deciding the verdict is a pure function over plain data (apply results, CRs, runtime-CRD list), with table-driven unit tests (label `unit`) like `baseline_verdict_test.go`.
- [x] #5 Proven to fail usefully: on a scratch branch, an app without `CreateNamespace` that needs its namespace, an unknown field, and a CR without CRD each fail with the app and object named; reverted.
- [x] #6 Passes for kind-helm, kind-olm, vind-helm and workload, each with its runtime-CRD list (kind-olm's may be long: that is the finding).
- [x] #7 Leaves no process, port or file behind; runs in a worktree.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:18Z

---

2026-12-22 — Done: `make rehearsal` (`REHEARSAL_ENV`, default the Hub's
Env) runs `test/rehearsal_test.go`. The verdict is `EvaluateRehearsal`
(`test/rehearsal.go`, unit tests in `rehearsal_verdict_test.go`); the lists
are `test/rehearsal/runtime-crds/<env>.yaml`.

- envtest publishes no 1.36.4 binaries: `.tool-versions` pins
  `envtest-v1.36.2`, the same minor as `validate.sh`'s 1.36.4. mise also puts
  its `kubectl` 1.36.2 on the PATH in this repo.
- `validate.sh` gained `KUBECONFORM=skip`, so the Rehearsal sees renders
  kubeconform would stop; it goes with kubeconform in Ticket 03.
- Applied as specified, plus: webhook configurations and APIServices last
  (with no controllers they would refuse or hide what follows), and a
  second pass for refused objects, as Argo CD retries.
- Proven on kind-helm: `.spec.replica` on the orders Deployment, an
  `example.com/Widget` CR, and infra-helm without `CreateNamespace` each
  failed naming app and object (gitea: `namespaces "gitea" not found`).
- Passes for all four Envs in ~40s each. Lists: kind-helm and vind-helm one
  entry (Gatekeeper's `K8sDisallowedRepos`), kind-olm eleven (OLM and the
  operators it installs), workload none.
- Finding fixed in its own commit: the Workload Cluster's argo-cd deployed
  five ServiceMonitors with no ServiceMonitor CRD there; they are off now.
  Not yet confirmed live (next `make cluster-workload-up`).

---
<!-- COMMENTS:END -->
