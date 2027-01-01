---
id: ARGO-16
title: 'git-server 01: The Hub reads its config from Gitea or another server'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.171Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/git-server/spec.md
type: task
ordinal: 16000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:13Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a user switches a running Hub from GitHub to the
in-cluster Gitea (or another server) and back, and from then on an edit in
the checkout reaches the Hub by pushing to that server, without GitHub. See
`../spec.md` for the settled decisions.

- A push target: pushes the current branch to the chosen server through a
  temporary clone with the repo URLs in `envs/*` rewritten (force push;
  creates the Gitea repo if missing). It also seeds `rendered` there if that
  branch is missing, unrewritten and never overwritten.
- A switch target: points the root app at the chosen server, or back at
  GitHub. For Gitea, pushes reach it through a free-port port-forward
  (`tools/host-port --free`), while Argo CD reads the in-cluster URL.
- A tofu variable for the repo URL the root app starts from (default
  GitHub), used by `envs/app-root.tmpl.yaml`, for an external server.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 After switching to Gitea, every Hub app's source is the Gitea URL, and the Hub is Synced/Healthy.
- [x] #2 An edit committed in the checkout and pushed with the push target is synced to the Hub; GitHub's `wip` is unchanged.
- [x] #3 Switching back to GitHub restores the GitHub URLs everywhere.
- [x] #4 `make test` passes on the Hub while it reads from Gitea.
- [x] #5 The README documents the choice and the loop; AGENTS.md lists the new targets (and which a worktree must not run).
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

2026-12-20 — Built and checked live on the Hub (kind-helm):
- `make gitea-push` + `make gitops-switch TO=gitea`: all 22 apps read from
  Gitea within 20s, all Synced/Healthy; `make test` passed.
- A local-only commit (a label on the `gateway` namespace) was live 6s after
  `make gitea-push` with no manual refresh (the push hook), and gone 8s after
  pushing its removal; GitHub's `wip` did not move.
- `make gitops-switch TO=github`: every app back on GitHub, Synced/Healthy.
- `gitops_repo_url` renders the same root app as before (tofu plan: no change
  to `yaml_body`). A later apply resets a switched root app to it.

Found on the way: Gitea needs `HTTP_PORT` (else an empty Service targetPort),
`webhook.ALLOWED_HOST_LIST: private` for the hook, and the `Recreate`
strategy (a rolling update crashloops on the RWO volume's locks).
Not checked live: kind-olm and vind (no cluster up); the hook looks the Argo
CD server Service up by name, which differs on kind-olm.

2026-12-20 — The choice moved to cluster creation on the human's request:
`make cluster-up GIT_SERVER=github|gitea|<repo URL>` (`make gitea-hub` for a
running Hub). Checked with a fresh Hub: `make cluster-down` then
`make cluster-up GIT_SERVER=gitea` booted from GitHub, waited for Gitea,
pushed `wip`, switched; all 22 apps read Gitea, Synced/Healthy, the push hook
exists, and `make test` passed (180s).

---
<!-- COMMENTS:END -->
