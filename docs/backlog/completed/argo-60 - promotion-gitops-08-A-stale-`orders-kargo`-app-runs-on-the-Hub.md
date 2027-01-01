---
id: ARGO-60
title: 'promotion-gitops 08: A stale `orders-kargo` app runs on the Hub'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:17Z'
field_updated_at:
  content: '2027-01-01T12:12:17.121Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 60000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:17Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** the Hub runs only the Rendered Configs of real Kargo
stages (`orders-test`, `orders-prod`), with no leftover `orders-kargo` app.

`rendered-apps` makes one `<app>-<stage>` app per folder under
`rendered/apps/<app>/` on the `rendered` branch. That branch still has a
`rendered/apps/orders/kargo` folder from 2025 (0ad0179, "feat: Introduced
kargo"), when `kargo` was an env name. There is no `kargo` Stage, so
nothing ever promotes it. It is the only owner of the Hub's `orders`
namespace (one Deployment and one Service, Synced and Healthy as of
2026-12-20), and it carries the annotation
`kargo.akuity.io/authorized-stage: kargo-default:kargo` for a Stage that
does not exist.

Deleting the folder on the `rendered` branch the Hub reads (Gitea) lets
`rendered-apps` prune the app, and its finalizer removes the namespace. If
GitHub's `rendered` keeps the folder, `make gitea-push` re-seeds it after
every Hub rebuild (promotion-gitops 07), so GitHub's copy needs the commit
too. A push to GitHub's `rendered` needs a human's OK.

The `rendered/` tree on `wip` is a stale seed that `rendered-apps` does not
read. Whether to delete it too is out of scope.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `rendered` on Gitea and on GitHub no longer has `rendered/apps/orders/kargo`.
- [x] #2 The Hub has no `orders-kargo` app and no `orders` namespace.
- [x] #3 `make test` (the Baseline) passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:17Z

---

2026-12-20 — Done. Deleted the folder on `rendered` with a separate commit
on each server: Gitea 2804511, GitHub 30883e9, so GitHub got only the
deletion and not Gitea's newer renders. After an appset refresh,
`rendered-apps` pruned `orders-kargo` and its `orders` namespace within
about 10s. `orders-test` and `orders-prod` kept their pins and stayed
Synced/Healthy, and `make test` passed (20 of 20).

---
<!-- COMMENTS:END -->
