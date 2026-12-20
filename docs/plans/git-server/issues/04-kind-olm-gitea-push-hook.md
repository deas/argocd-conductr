# 04 — kind-olm's Gitea push hook does not refresh its Argo CD

Status: claimed @claude
Blocked by: none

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

- [ ] Each flavor's Gitea names its own node in `ROOT_URL`.
- [ ] Live on kind-olm: after a `make gitea-push HUB_CLUSTER=argocd-conductr`,
      the root app is on the new commit within seconds, with no hard refresh.
- [ ] The Hub's push hook still works (live on the Hub when it is up), and
      `tools/validate.sh` passes for every env.
