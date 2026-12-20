# 03 — The workload cluster reads its Gate from Gitea via the Gateway

Status: ready-for-agent
Blocked by: 02 (and promotion-gitops 06 for the end-to-end check)

**What to build:** with the Hub and Kargo on Gitea, whole-env promotion still
reaches the workload cluster: it reads `stage/cluster-prod` from the Hub's
Gitea through the `hub` Gateway.

- An HTTPRoute for Gitea on the `hub` Gateway, next to Argo CD's.
- The workload cluster's Argo CD reads the Gateway address of Gitea.
- vind has no Gateway; it must not need one.

- [ ] A `cluster-test` → `cluster-prod` promotion on Gitea lands on the
      workload cluster, Synced/Healthy.
- [ ] The Hub's Baseline still passes; vind still validates without the
      Gateway API.
