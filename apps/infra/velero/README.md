# Velero file-system backups on the Hub

A Trial (trials Ticket 06). Velero backs up Kubernetes resources and the
contents of pod volumes into an S3 bucket inside the cluster. It needs no CSI
snapshots, so kind's `standard` StorageClass (`rancher.io/local-path`) is
enough.

## What runs

All in the `velero` namespace, as two elements of `appset-infra-helm.yaml`
(`kind-helm` and `kind-olm`):

- `seaweedfs` (`apps/infra/seaweedfs`): one all-in-one SeaweedFS pod on a
  10Gi PVC, serving S3 at `http://seaweedfs-all-in-one.velero.svc:8333`.
  A post-install hook creates the `velero` bucket.
- `velero` (this folder): the server with the AWS object-store plugin and
  the node agent, which copies volume contents with Kopia.
  `defaultVolumesToFsBackup` is on, so every pod volume in a backed-up
  namespace is included without Velero annotations (but see Limits: the
  PVC itself needs one).

Both read the `velero-s3` Secret, which the `velero` app ships as a
SealedSecret (in `envs/kind/values.yaml`, sealed with `assets/kubeseal.pem`):
`seaweedfs_s3_config` holds the store's S3 identity, and `cloud` holds the
same key pair as an AWS credentials file for Velero. On a fresh sync the
SeaweedFS pod waits until that Secret exists.

To replace the credential, seal a new Secret with both keys:

```sh
ak=$(openssl rand -hex 10) sk=$(openssl rand -hex 20)
kubectl create secret generic velero-s3 -n velero --dry-run=client -o yaml \
  --from-literal=seaweedfs_s3_config="$(printf '{"identities":[{"name":"velero","credentials":[{"accessKey":"%s","secretKey":"%s"}],"actions":["Admin","Read","Write","List","Tagging"]}]}' "$ak" "$sk")" \
  --from-literal=cloud="$(printf '[default]\naws_access_key_id=%s\naws_secret_access_key=%s\n' "$ak" "$sk")" |
  kubeseal --cert assets/kubeseal.pem --format yaml
```

and put the result under `extraObjects` in `envs/kind/values.yaml`.

## Backup and restore

With the `velero` CLI (its version should match the server's, v1.18), or
`kubectl -n velero exec deploy/velero -- /velero ...`:

```sh
velero backup-location get                     # default: Available
velero backup create gitea-1 --include-namespaces gitea --wait
velero backup describe gitea-1 --details       # Pod Volume Backups: Completed
velero restore create --from-backup gitea-1 \
  --namespace-mappings gitea:gitea-restore \
  --exclude-resources services,ciliumendpoints.cilium.io --wait
kubectl delete ns gitea-restore                # when done
```

Leave Services out of a restore beside the original: Gitea's `gitea-http`
pins NodePort 30300, which the original holds, so restoring it fails the
restore (`PartiallyFailed`). CiliumEndpoints belong to the original pods and
only add warnings.

Restoring into a new namespace leaves the original, and everything else Argo
CD manages, untouched. Restoring over a namespace Argo CD manages would fight
its sync: Argo CD wins.

## Limits

- Only `local` PVs are backed up, not hostPath ones. kind's local-path
  provisioner makes hostPath PVs unless the PVC carries the annotation
  `volumeType: local` (Gitea's does, `apps/infra/gitea/envs/kind`). The
  annotation only counts when the PVC is created. `make cluster-up` syncs
  the Hub from GitHub before it switches to Gitea, so a change to Gitea's
  PVC must be on GitHub before the cold rebuild that should pick it up. Without it a backup still
  completes, with a warning that the volume "is a hostPath volume which is
  not supported for pod volume backup".
- The store lives in the cluster: `make cluster-down` deletes the backups
  with it. Backups that survive a rebuild need a store outside the cluster.
- No CSI snapshots and no `snapshot-controller`: those need a CSI driver
  (e.g. Rook, now in deas/k8s-ceph).
- No schedules: backups are taken by hand.
- File-system backup reads volumes through the node agent's hostPath mount,
  so it copies files, not a crash-consistent snapshot. Quiesce writers (or
  accept the risk) for databases.
- One SeaweedFS pod on one PVC: losing that volume loses every backup.
