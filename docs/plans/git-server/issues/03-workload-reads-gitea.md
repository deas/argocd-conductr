# 03 — The workload cluster reads its Gate from the Hub's Gitea

Status: done
Blocked by: 02 (and promotion-gitops 06 for the end-to-end check)

**What to build:** with the Hub and Kargo on Gitea, whole-env promotion still
reaches the workload cluster: it reads `stage/cluster-prod` from the Hub's
Gitea.

- Gitea has one URL for everything: the Hub node's container name and a
  fixed NodePort, `http://argocd-conductr-helm-control-plane:30300/…`,
  which every container and pod on the `kind` network resolves.
- `make cluster-workload-up` starts the workload cluster from that URL when
  the Hub reads Gitea; its Kargo shard may send credentials over http.

- [x] A `cluster-test` → `cluster-prod` promotion on Gitea lands on the
      workload cluster, Synced/Healthy.
- [x] The Hub's Baseline still passes; vind still validates.

## Comments

2026-12-20 — Changed with the human from the Gateway route: the Gateway's
IP can change per rebuild, and Argo CD's route takes every path, so Gitea
would need a hostname nothing resolves. The node name + NodePort URL stays
the same across rebuilds and keeps the push hook matching. It names the
Hub's node, so kind-olm (cluster `argocd-conductr`) would need its own
value.

2026-12-20 — Built and checked live. Gitea serves on NodePort 30300 with
`ROOT_URL` = the node URL; a Hub pod reached its own node by name on a
NodePort (HTTP 200). The live Hub moved: switch to GitHub, Gitea's headless
Service deleted once (`clusterIP` is immutable; a fresh Hub does not need
this), then `make gitea-hub`: all 22 apps on the node URL, Synced/Healthy;
the push hook still synced a test commit in 8s.
`make cluster-workload-up` (default Gitea) started the workload cluster from
the node URL; `make kargo-connect`; all its apps Synced/Healthy.
`make kargo-cluster-demo` passed: APP_VERSION 7 from `wip` → `cluster-test`
(Hub, verified via `reflector`) → `cluster-prod`, and the workload
cluster's `orders` ran 7. The Hub's Baseline passed; all envs validate
(kind-helm, kind-olm, vind-helm, workload).
