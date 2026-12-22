# 01 — validate.sh leaves a render directory, for every Env

Status: ready-for-agent
Blocked by: none

Spec: [sync-rehearsal](../spec.md). Lane-safe.

**What to build:** `tools/validate.sh` can leave what it renders in a
directory the caller names: one render per Argo CD app, beside that app's
sync options (at least `CreateNamespace`, `ServerSideApply`) and its
destination namespace. Its coverage grows to every source an Env syncs,
rendered from the working tree.

- [ ] Given an output directory, `validate.sh <env>` writes one render per
      app plus its sync options and destination namespace there; without
      one, it behaves as today (temp directory, removed on exit).
- [ ] `rendered-apps` is covered: each `<app>-<stage>` is rendered from
      `apps/apps/<app>/stages/<stage>` in the working tree, not from the
      `rendered` branch.
- [ ] The `workload` Env is covered: its plain Applications (argo-cd, the
      Kargo shard, `orders` from `apps/apps/orders/envs/kind` in the working
      tree, not `stage/cluster-prod`).
- [ ] kubeconform still passes for all four Envs on the wider coverage, and
      CI runs it for `workload` too.
- [ ] The render format is documented in one place, for the Rehearsal and
      auth-security 02's policy check to read.
