# 09 — Fail when the tracked-branch pins do not match the branch

Status: ready-for-agent
Blocked by: none

**What to build:** a static check that fails when a long-lived branch
(`main` or `wip`) carries pins for the other branch, so a raw `wip` → `main`
merge cannot reach a cluster silently.

The branch a cluster tracks is written into the content. The root app
manages itself (`envs/<env>/app-root.yaml` lives under the path it syncs),
so a Hub on `main` that syncs a merge from `wip` re-points itself and every
appset back to `wip`. Nothing fails; the Hub just drifts to the other branch.

The tracked-branch pins are the values `make set-gitops-rev` moves, plus
the places it does not reach:

- `revision:` / `targetRevision:` under `envs/**` equal to the tracked
  branch (today `wip`). Chart versions, `rendered` and `stage/*` are other
  pins and stay out of scope.
- `targetRevision:` in `envs/app-root.tmpl.yaml`.
- The Warehouse `branch:` subscriptions in `assets/kargo/manifest-kargo.yaml`.

On `main` and `wip`, every one of them must name that branch. Other
branches, including Lanes (`feature-*`), skip the check: they inherit `wip`'s
pins on purpose.

Shape: a cluster-free unit test (label `unit`) in `test/`, so CI's existing
`go test ./test -ginkgo.label-filter=unit` step runs it. It takes the branch
from `GITHUB_REF_NAME` or `GITHUB_BASE_REF` in CI (a PR into `main` is checked
against `main`), and from `git rev-parse --abbrev-ref HEAD` locally.

When ticket 10 lands, the pins it removes leave this check with nothing to
compare. Then narrow it to "no `main`/`wip` literal remains in those
places" rather than delete it.

- [ ] The test fails on a `main` checkout that has `wip` pins (show it with a
      scratch branch named `main` in a temp clone, or a table test over
      fixtures), and passes on today's `wip`.
- [ ] It skips with a clear message on any other branch.
- [ ] A PR into `main` is checked against `main`.
- [ ] `docs/workflow.md` (Static checks) mentions it.

## Comments
