# 13 — A fresh clone reaches the Baseline with no key

Status: done

Main checkout only to prove (`make cluster-up`, `make test`).

**Why:** the README invites readers to try every kind cluster now, with no
cloud account, external service or key. Until this Ticket, `make cluster-up`
refused without the maintainer's sealed-secrets key, and three SealedSecrets
in git only unsealed with it: `custom-ca` (the CA behind the ClusterIssuer
`cluster`), `velero-s3` (the Velero Trial's S3 credentials) and an unused
Slack token for Argo CD Notifications.

**What:**

- [x] `custom-ca` is made by cert-manager in the cluster (a self-signed
      ClusterIssuer `custom-ca-bootstrap` and a CA Certificate), in the
      `private` app.
- [x] `velero-s3` is made by a PreSync Job in the `velero` app with a random
      key pair when missing; an existing Secret is left alone.
- [x] The unused Slack SealedSecret is gone; the chart creates an empty
      `argocd-notifications-secret`. Wiring alerts out adds a token back.
- [x] `bootstrap_path` files are optional: OpenTofu applies the ones that
      exist, so an owner's key still works.
- [x] README ("Try it now", Secrets), AGENTS.md, Copilot, CONTEXT.md
      (Out-of-git Input), `docs/workflow.md`, `docs/vind.md`, the Velero
      README.
- [x] Static checks: the Sync Rehearsal of kind-helm, kind-olm and
      vind-helm, `make policy-check`, `make lint`, unit tests; the Job's
      script run against a stand-in `kubectl`.
- [x] Proven in the Main checkout: with `secret-sealed-secrets.yaml` moved
      aside, `make cluster-down && make cluster-up && make test` passes;
      `velero-s3` and `custom-ca` exist, the ClusterIssuer `cluster` is
      Ready, and a Velero backup completes. Then the same with the key back.

2026-12-22 — Keyless cold rebuild proven in the Main checkout: Baseline
passes, `custom-ca` and the ClusterIssuer `cluster` Ready, the Job made
`velero-s3`, a backup of `orders-test` Completed (35/35). The keyed rebuild
then found a transition bug: the Hub boots from GitHub's older `wip`, so the
old SealedSecret `velero-s3` unsealed first; the Job saw that Secret and
kept it, and pruning the SealedSecret then deleted it. The Job now releases
a `velero-s3` that something still owns (ownerReferences removed, Role gains
`patch`), so a Hub moving from the old commit keeps its credential.

2026-12-22 — Keyed cold rebuild with the fix: the Job released `velero-s3`
from the old SealedSecret, the Secret survived the prune, the Baseline
passes and a backup of `orders-test` Completed (33/33). Done.
