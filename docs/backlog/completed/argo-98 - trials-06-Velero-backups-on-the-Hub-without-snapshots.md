---
id: ARGO-98
title: 'trials 06: Velero backups on the Hub, without snapshots'
status: done
assignee: []
created_date: '2027-01-01T12:12:11Z'
updated_date: '2027-01-01T12:12:21Z'
field_updated_at:
  content: '2027-01-01T12:12:21.243Z'
labels: []
milestone: m-13
dependencies: []
documentation:
  - docs/plans/trials/spec.md
type: task
ordinal: 98000
workflow_history:
  - at: '2027-01-01T12:12:11Z'
    status: done
  - at: '2027-01-01T12:12:21Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** Velero runs on the Hub as a Trial. It backs up
Kubernetes resources and volume contents to S3-compatible object storage in
the cluster, and a backup restores. It needs no CSI snapshots, so kind's
`local-path` storage is enough.

Velero was introduced (2024-12) for Rook Ceph's CSI snapshots. Rook moved to
its own repo (deas/k8s-ceph), so the leftover values in `apps/infra/velero`
point at storage that is gone: no bucket, no credentials, region `dummy`, CSI
snapshot data movement on. No env has ever deployed it. The Hub's only
StorageClass is kind's `standard` (`rancher.io/local-path`), which cannot
snapshot. The node agent's file-system backup (Kopia) works with it.

Out of scope: CSI snapshots and `snapshot-controller` (they need a CSI driver,
such as Rook from k8s-ceph); a store outside the cluster; scheduled backups.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An S3-compatible store runs in the `velero` namespace as a single pod on a `standard` PVC. Pick a maintained chart (e.g. Garage or SeaweedFS; check MinIO's current state before choosing it). A bucket for Velero exists after a sync with no manual step.
- [x] #2 The store's credentials come from one SealedSecret (sealed with `assets/kubeseal.pem`), which both the store and Velero read.
- [x] #3 `apps/infra/velero` values drop the Rook bits: no CSI feature flag, no snapshot data movement, no VolumeSnapshotLocation. The storage location points at the in-cluster store (`s3Url`, `s3ForcePathStyle`, a real region, the bucket and the credential). The node agent runs, and `defaultVolumesToFsBackup` is on. The plugin image is a current release that matches the Velero version.
- [x] #4 Velero and the store are elements of `appset-infra-helm.yaml` in `kind-helm` and `kind-olm`, with pinned current chart versions. `tools/validate.sh` passes for both envs.
- [x] #5 The Hub stays at its Baseline: `make test` passes with Velero and the store Synced/Healthy, and the BackupStorageLocation is `Available`.
- [x] #6 A backup of the `gitea` namespace (it has a 10Gi PVC with real data) completes with its volume data. Restoring it into a new namespace (`--namespace-mappings gitea:gitea-restore`) brings back the PVC contents. Restoring beside the original does not touch the namespaces Argo CD manages. Delete the restored namespace afterwards.
- [x] #7 `apps/infra/velero/README.md` says what this setup is, how to run a backup and a restore, and its limits.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:21Z

---

2026-12-21 — Written from option 1 in a conversation with a human; option 2
(revive the CSI-snapshot design) was not chosen. Known limit: the store lives
inside the cluster, so `make cluster-down` deletes the backups with it.
Backups that survive a rebuild need a store outside the cluster (e.g. a
container on the host, which must not take a fixed host port, see AGENTS.md
"Per machine"); add a Ticket for that if it is wanted.

2026-12-21 (agent): Velero 1.18.2 and SeaweedFS run on the Hub (commit
`0222a93`): both apps Synced/Healthy, the BackupStorageLocation `Available`
(its first check fails while the store starts; the next one, a minute later,
passes). Blocker for the gitea criterion: Velero's file-system backup skips
hostPath PVs ("is a hostPath volume which is not supported for pod volume
backup"), and kind's local-path provisioner makes hostPath PVs by default,
Gitea's included. A backup of `gitea` completes without its data. A PVC
annotated `volumeType: local` gets a `local` PV from the same provisioner,
and that one works: a probe namespace backed up and restored into another
namespace with its file intact. Gitea's PVC needs that annotation, which
only takes effect when the PVC is created (a cold rebuild, or deleting the
Hub's Gitea data).
The human chose the annotation on Gitea's PVC plus a cold Hub rebuild.

2026-12-21 (agent): Done. The annotation reached the PVC only after `wip`
was on GitHub: `make cluster-up` syncs from GitHub first, so the first
rebuild still made a hostPath PV. After the second cold rebuild Gitea's PV
is `local`, `make test` passes, Velero, SeaweedFS and Gitea are
Synced/Healthy and the BackupStorageLocation is `Available`. A backup of
`gitea` copied its `data` volume (9,074,555 bytes). Restored into
`gitea-restore`, a marker file written before the backup and the
`argocd-conductr.git` repo came back, while `gitea` itself stayed
Synced/Healthy. The restore needs `--exclude-resources
services,ciliumendpoints.cilium.io`: Gitea's Service pins NodePort 30300,
which made the first restore `PartiallyFailed`. The restored namespace, the
marker, the backup and the restores are deleted.

---
<!-- COMMENTS:END -->
