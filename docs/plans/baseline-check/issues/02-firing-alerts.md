# 02 — Firing alerts join the Baseline

Status: ready-for-agent
Blocked by: 01

Spec: [baseline-check](../spec.md). Needs the Main checkout's live Hub — not a
Lane task.

## What to build

The Hub Baseline check also requires that Prometheus's firing alerts are
exactly `{Watchdog}`. Find the Hub's Prometheus through the Service the
prometheus-operator governs (in any namespace; no hard-coded namespace, so
`openshift` Ticket 02's renaming can't break it), and read its alerts API
through the Kubernetes API server's service proxy (no port-forward, no host
port). Extend the plain data and the pure verdict function. Firing alerts
other than `Watchdog` fail, named with their identifying labels (alert name,
job, namespace, Application name where present). Pending alerts are ignored.

## Acceptance criteria

- [ ] Table-driven cases pass without a cluster: only Watchdog firing → met; another alert firing → not met, naming it with its labels; non-Watchdog alerts only pending → met; Watchdog missing → not met.
- [ ] No Prometheus Service found, more than one found, or the alerts API unreachable → the check fails with a clear reason (never "no alerts").
- [ ] `make test` passes against a Hub that meets the Baseline.
- [ ] Against a Hub with a non-Watchdog alert firing, `make test` fails and names that alert.
