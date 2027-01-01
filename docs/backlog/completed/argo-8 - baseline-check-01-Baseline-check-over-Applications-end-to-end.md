---
id: ARGO-8
title: 'baseline-check 01: Baseline check over Applications, end to end'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:12Z'
field_updated_at:
  content: '2027-01-01T12:12:12.494Z'
labels: []
milestone: m-2
dependencies: []
documentation:
  - docs/plans/baseline-check/spec.md
type: task
ordinal: 8000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:12Z'
    checked: {ac: [1, 2, 3, 4, 5, 6]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Spec: [baseline-check](../../plans/baseline-check/spec.md). Needs the Main checkout's live Hub — not a
Worktree task.

### What to build

`make test`, run against the live Hub, answers "does every Argo CD Application
meet the Baseline?". A new "Hub Baseline" spec in the cluster test suite polls,
up to a settle timeout (default 20 minutes, overridable by an environment
variable), until every Application in every namespace is Synced and Healthy,
and passes as soon as that holds. Otherwise it fails with the last poll's
reasons: each offending Application with its sync status, health status and
health message.

Prefactor first: lift the suite's kubeconfig/client setup (today inline in
the Argo CD server spec) into one shared helper both specs use. Read
Applications with a dynamic client, with no dependency on Argo CD's Go module.
Turn the read into plain data and evaluate it with a pure function returning
a verdict (met, or not met with reasons). The Ginkgo spec only reads,
evaluates, and asserts.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Table-driven unit tests of the pure verdict function pass without a cluster: all Synced/Healthy → met; one OutOfSync → not met, naming it; one Degraded → not met, naming it with its message; zero Applications → not met.
- [x] #2 `make test` passes against a Hub that meets the Baseline, well before the timeout.
- [x] #3 `make test` fails, after the timeout, against a Hub with an Application that is not Synced or not Healthy, and the failure names it and its state.
- [x] #4 The settle timeout can be overridden through an environment variable.
- [x] #5 The suite only reads cluster state.
- [x] #6 The existing Argo CD server spec still passes, using the shared client helper.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

- Done in 4234b73. Proven on the live Hub: passed on the first poll; a
  deliberately broken metrics-server chart version (7668aaf, reverted in
  15e2f52) failed after `BASELINE_SETTLE_TIMEOUT=1m` with
  `Application argocd/metrics-server is Unknown/Healthy`. `go test` needed
  `-timeout 1h` (its 10m default is shorter than the settle timeout) and
  `-count=1` (a cached result says nothing about the live Hub). After the
  revert, `make test` passed once Argo CD caught up (195s). The
  unit tests carry the `unit` label (`go test ./test -ginkgo.label-filter=unit`
  runs them without a cluster). The old server spec was already broken
  (wrong Deployment name for the helm release) and is fixed.
- Follow-up for ticket 04 or later: an `Unknown` sync status carries its
  cause (e.g. the missing chart version) in the Application's conditions,
  not the health message. Reporting conditions would make that failure
  self-explanatory.

---
<!-- COMMENTS:END -->
