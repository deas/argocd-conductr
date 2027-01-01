---
id: ARGO-17
title: 'git-server 02: Kargo promotes into the chosen server'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.289Z'
labels: []
milestone: m-4
dependencies:
  - ARGO-16
documentation:
  - docs/plans/git-server/spec.md
type: task
ordinal: 17000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:13Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** with the Hub on Gitea, Kargo's per-app promotion writes
the Rendered Configs into Gitea, and the Hub syncs them from there.

- `make kargo-setup` takes the chosen server: the repo URLs in
  `assets/kargo/manifest-kargo.yaml` and the git credentials follow it.
  Gitea uses the chart's admin login (a local throwaway); GitHub still
  needs `GITHUB_USERNAME`/`GITHUB_PAT`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 On Gitea, promoting `orders` test → prod writes `rendered` on Gitea, and `orders-test`/`orders-prod` sync from it.
- [x] #2 On GitHub, `make kargo-setup` behaves as before.
- [x] #3 docs/kargo-promotion.md covers both servers.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

2026-12-20 — The live check of `argo-cd-rollouts` 02 (the canary Rollout in
stage `test`) needs a Kargo promotion; it can be done here.

2026-12-20 — Built and checked live on the Hub reading its Gitea (the
default). `make kargo-setup` (now `tools/kargo-setup`) picks the server from
the root app: Gitea's admin login, or `GITHUB_USERNAME`/`GITHUB_PAT` for
GitHub. Kargo refuses credentials over plain http by default, so the kind
overlay sets `controller.allowCredentialsOverHTTP` (in-cluster traffic, a
throwaway login). `make kargo-demo` passed twice (APP_VERSION 5, then 6):
Freight discovered from Gitea, auto-promoted into `test`, verified, promoted
to `prod`; `rendered` on Gitea got the renders, GitHub's `rendered` did not
move. The demo pushes its bump with `make gitea-push` on Gitea.
On GitHub, not re-run live (it needs a PAT); the GitHub path is the old one
with the URL and login now passed in.

---
<!-- COMMENTS:END -->
