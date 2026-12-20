# 03 — The workload cluster reads its Gate from the Hub's Gitea

Status: claimed @claude
Blocked by: 02 (and promotion-gitops 06 for the end-to-end check)

**What to build:** with the Hub and Kargo on Gitea, whole-env promotion still
reaches the workload cluster: it reads `stage/cluster-prod` from the Hub's
Gitea.

- Gitea has one URL for everything: the Hub node's container name and a
  fixed NodePort, `http://argocd-conductr-helm-control-plane:30300/…`,
  which every container and pod on the `kind` network resolves.
- `make cluster-workload-up` starts the workload cluster from that URL when
  the Hub reads Gitea; its Kargo shard may send credentials over http.

- [ ] A `cluster-test` → `cluster-prod` promotion on Gitea lands on the
      workload cluster, Synced/Healthy.
- [ ] The Hub's Baseline still passes; vind still validates.

## Comments

2026-12-20 — Changed with the human from the Gateway route: the Gateway's
IP can change per rebuild, and Argo CD's route takes every path, so Gitea
would need a hostname nothing resolves. The node name + NodePort URL stays
the same across rebuilds and keeps the push hook matching. It names the
Hub's node, so kind-olm (cluster `argocd-conductr`) would need its own
value.
