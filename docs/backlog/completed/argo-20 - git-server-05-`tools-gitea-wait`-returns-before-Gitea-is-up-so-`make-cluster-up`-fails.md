---
id: ARGO-20
title: >-
  git-server 05: `tools/gitea wait` returns before Gitea is up, so `make
  cluster-up` fails
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.637Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/git-server/spec.md
type: task
ordinal: 20000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:13Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** on a fresh Hub, `make cluster-up` runs `gitea-hub` to the end
without a second try. `tools/gitea wait` returns only once Gitea's API answers.

Seen on 2026-12-21 when the Hub was rebuilt from `main`. `tools/gitea wait`
returned straight away. The `gitea-push` after it then failed with "Gitea
is not reachable - is the gitea app synced?", and `cluster-up` stopped
before `gitops-switch`. The Hub kept reading GitHub. At that point the
`gitea` app was Synced/Progressing. Its pod became Ready about a minute
later, and `make gitea-hub` then worked unchanged.

Likely cause, not yet confirmed: `wait_for_gitea` only checks that the
`gitea` Application's health is `Healthy`. Argo CD reports a newly created
Application, one with no resources yet, as Healthy until its first sync
creates them. So the check can pass before the Deployment exists. After
that, `wait_for_api` gives the port-forward only 20 seconds.

Possible fixes, pick the simplest that holds:
- Also require `.status.sync.status` to be `Synced` and the Deployment to
  exist and be ready (`kubectl -n gitea rollout status deploy/gitea`).
- Or have `wait` poll Gitea's `/api/v1/version` through the port-forward
  until the same 10-minute limit.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `tools/gitea wait` does not return until a push would succeed. The kind-olm path (`HUB_CLUSTER=argocd-conductr`, `cluster-olm-up`) works the same way.
- [x] #2 Live, on the Main checkout: a cold `make cluster-down && make cluster-up` finishes with the root app reading Gitea, and `make test` passes. This step is for a human or the Main checkout, not a worktree.
- [x] #3 A timeout still fails with a clear message, and not after more than 10 minutes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

Done on 2026-12-21 (static part): `wait` no longer reads the Application's
health. It polls the `gitea` Deployment for a ready pod (the Deployment may
not exist yet), then checks `/api/v1/version` through the same
port-forward `push` uses, all within 10 minutes. It returned in ~1 s on the
running Hub, kept polling on a cluster without Gitea, and timed out with
the namespace and context named.

Live on 2026-12-21: a cold `make cluster-down && make cluster-up` ran
`gitea-hub` to the end on the first try (about 4 minutes), the root app
reads Gitea, and `make test` passed.

---
<!-- COMMENTS:END -->
