# 03 — CSR auto-approval — introduce csr-approver

Status: wontfix — OCM dormant; multi-cluster is the Argo CD pull model
Blocked by: none

CSR auto-approval — introduce [`csr-approver`](https://github.com/deas/csr-approver) (ACM auto-approves; OSS approvers target cert-manager/kubelet only).

## Comments

2026-12-20 — wontfix: multi-cluster here is the Argo CD pull model (Workload
Cluster runs its own Argo CD + Kargo shard); OCM was dormant on the Hub and
its components were taken off it. Code stays in `apps/infra/`; reopen to
revisit.
