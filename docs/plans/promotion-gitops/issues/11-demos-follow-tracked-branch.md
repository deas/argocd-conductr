# 11 — Kargo demos hardcode `wip` as their source branch

Status: done
Blocked by: none

**What to build:** `tools/kargo-promo-demo.sh` and `tools/kargo-cluster-demo.sh`
work with the branch the checkout tracks, the way `tools/gitops-push` does,
instead of a hardcoded `source_branch=wip`.

Seen on 2026-12-21 when the demos ran from `main`, with the Hub on its Gitea.
They worked: on Gitea they push through `make gitea-push`, which pushes the
current branch. The only symptom was the final log line, "promoted wip -> …".
On GitHub, though (`tools/gitea active` false), `push_source` runs
`git push origin wip`. A demo run from `main` would therefore push its
version-bump commit to `wip`, while the Warehouses, set up from `main`,
watch `main`. The comments in both scripts and in
`assets/kargo/manifest-kargo.yaml` also say "wip".

Read the tracked branch the way `tools/gitops-push` does
(`.spec.source.targetRevision` of `envs/kind-helm/app-root.yaml`), or from
the Warehouse's subscription. Once Ticket 10 lands, that pin is gone, so
the demo should take it from the Warehouse or the cluster.

Acceptance criteria:
- [x] Neither demo script names `wip`. On GitHub, a run from `main` pushes
      to `main`, and a run from `wip` pushes to `wip`.
- [x] Log lines and comments name the actual branch, or none.
- [x] Live on the Hub (Main checkout): `make kargo-demo` and
      `make kargo-cluster-demo` still pass on Gitea.

## Comments

2026-12-21: Both demos read the branch from their Warehouse on the Hub
(`.spec.subscriptions[0].git.branch`, which `make kargo-setup` applied from
the checkout), so they keep working once Ticket 10 drops the envs pin. They
refuse to run when the checkout is on another branch: the bump commit must
land on the watched branch to become Freight, on Gitea (`make gitea-push`
pushes the current branch) as on GitHub. Checked live: from a scratch branch
`make kargo-demo` stops with "Warehouse 'orders' watches 'wip' but the
checkout is on 'scratch-11'".
Both demos then passed live on the Hub's Gitea from `wip`: `make kargo-demo`
(APP_VERSION 11, "promoted wip -> test -> prod") and
`make kargo-cluster-demo` (12, wip -> cluster-test -> cluster-prod).
