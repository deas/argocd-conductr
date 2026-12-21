# 02 — OLM-based OCM install requires hub registration-operator

Status: wontfix — OCM dormant; multi-cluster is the Argo CD pull model
Blocked by: none

OLM-based OCM install still requires the [hub registration-operator](../../../../apps/infra/registration-operator-hub) — investigate why.

## Comments

2026-12-20 — wontfix: multi-cluster here is the Argo CD pull model (Workload
Cluster runs its own Argo CD + Kargo shard); OCM was dormant on the Hub and
its components were taken off it. Code stays in `apps/infra/`; reopen to
revisit.
