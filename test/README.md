# What belongs in `test/`

The Ginkgo suite here gives **verdicts about the repo's health**, not
checks of single components. Each verdict is a pure function with
table-driven unit tests (label `unit`), behind a thin layer that reads the
cluster, the repo or a render.

| Label | What it judges | Run by |
| --- | --- | --- |
| `cluster` | The Hub's Baseline, on the live cluster | `make test` (Main checkout only) |
| `unit` | The pure parts of every verdict, plus repo-wide rules: documented `make` targets, tracked-branch pins | `go test ./test -ginkgo.label-filter=unit` (any checkout, CI) |
| `pins` | The Shared Components' pins against flux-conductr's `wip` on GitHub; the list is `shared-components.yaml` | `make shared-pins` (any checkout, CI) |
| `rehearsal` | The Sync Rehearsal of one Env, on a throwaway API server; each Env's runtime-CRD list is in `rehearsal/runtime-crds/` | `make rehearsal` (any checkout; CI from sync-rehearsal 03) |

A new spec belongs here when it judges the Hub or the repo as a whole.
It does not belong here when:

- **it checks one component's health.** A component is healthy when its
  Application is Synced and Healthy and none of its alerts fire, which the
  Baseline already judges. Give the component a health check Argo CD
  understands, or an alert, instead.
- **another tool owns the check:** Prometheus rules (`make test-prom-rules`),
  admission policies (`make policy-check` for Kyverno, `make gator-verify` for kind-olm's Gatekeeper), rendering (`tools/render-env.sh`).
- **it is about a cluster other than the Hub.** The Baseline is Hub-only;
  other clusters are checked statically until a Ticket says otherwise.
