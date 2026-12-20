# 01 — Baseline check over Applications, end to end

Status: ready-for-agent
Blocked by: none

Spec: [baseline-check](../spec.md). Needs the Main checkout's live Hub — not a
Lane task.

## What to build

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

## Acceptance criteria

- [ ] Table-driven unit tests of the pure verdict function pass without a cluster: all Synced/Healthy → met; one OutOfSync → not met, naming it; one Degraded → not met, naming it with its message; zero Applications → not met.
- [ ] `make test` passes against a Hub that meets the Baseline, well before the timeout.
- [ ] `make test` fails, after the timeout, against a Hub with an Application that is not Synced or not Healthy, and the failure names it and its state.
- [ ] The settle timeout can be overridden through an environment variable.
- [ ] The suite only reads cluster state.
- [ ] The existing Argo CD server spec still passes, using the shared client helper.
