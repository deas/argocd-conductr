---
id: ARGO-19
title: 'git-server 04: kind-olm''s Gitea push hook does not refresh its Argo CD'
status: done
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:12:13Z'
field_updated_at:
  content: '2027-01-01T12:12:13.524Z'
labels: []
milestone: m-4
dependencies: []
documentation:
  - docs/plans/git-server/spec.md
type: task
ordinal: 19000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: done
  - at: '2027-01-01T12:12:13Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a `make gitea-push HUB_CLUSTER=argocd-conductr` reaches
kind-olm's Argo CD within seconds, as a push to the Hub's Gitea does.

Gitea's `DOMAIN` and `ROOT_URL` are set to the Hub's node,
`argocd-conductr-helm-control-plane`, in the shared Gitea values that every
flavor uses. Each push event therefore names the Hub's repo URL. kind-olm's
apps read `argocd-conductr-control-plane`, so Argo CD matches none of them
and only picks up the push on its next poll, about 3 minutes later. Seen
on 2026-12-20 (olm-operators 04): the endpoint was reachable from Gitea, but
the `operators` app stayed on the old commit until a hard refresh.

Clone URLs shown in Gitea's UI and API name the Hub's node too.

Status before the conversion: done — the Hub's side checked statically (Hub stopped)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Each flavor's Gitea names its own node in `ROOT_URL`.
- [x] #2 Live on kind-olm: after a `make gitea-push HUB_CLUSTER=argocd-conductr`, the root app is on the new commit within seconds, with no hard refresh.
- [x] #3 The Hub's push hook still works (live on the Hub when it is up), and `tools/validate.sh` passes for every env.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:13Z

---

2026-12-20 — Done. The `infra-helm` template in every flavor takes an
optional element field `helmValues`, rendered into `helm.values`, which
overrides the values files. kind-olm's `gitea` element uses it to set
`DOMAIN`/`ROOT_URL` to `argocd-conductr-control-plane`. Every other element
sets nothing and renders as before. Live on kind-olm: Gitea restarted with
the new `ROOT_URL`, repos kept on its volume. After a `make gitea-push
HUB_CLUSTER=argocd-conductr`, the root app moved to the new commit in 2s
with no hard refresh (before: only the ~3 min poll). The Hub was stopped,
so its side is checked statically: its `gitea` element sets no
`helmValues`, so its config is unchanged, and `tools/validate.sh` passes
for kind-helm, kind-olm and vind-helm. A push to the Hub after its restart
shows it live.

---
<!-- COMMENTS:END -->
