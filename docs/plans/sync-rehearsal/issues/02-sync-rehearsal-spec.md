# 02 — The Sync Rehearsal spec

Status: ready-for-agent
Blocked by: 01

Spec: [sync-rehearsal](../spec.md). Lane-safe.

**What to build:** a Ginkgo spec in `test/`, label `rehearsal`, that for one
Env (`REHEARSAL_ENV`, default `kind-helm`) renders through `validate.sh`
(Ticket 01), starts a throwaway envtest API server, applies the render the
way Argo CD would sync it from scratch, and fails naming every app and object
the API server refuses.

- [ ] The envtest binaries (kube-apiserver, etcd) are pinned through mise
      at the Kubernetes version `validate.sh` targets; nothing outside
      mise is installed.
- [ ] Apply order: every rendered CRD (waiting until established), then a
      namespace for each app with `CreateNamespace=true`, then each app's
      objects by server-side apply with `fieldValidation=Strict`.
- [ ] Each Env has a checked-in runtime-CRD list: group/kind plus the
      reason it is registered at runtime. A CR whose CRD is in no render and
      not on the list fails; a CR covered by the list is reported "not
      checked"; a list entry no CR uses fails.
- [ ] Deciding the verdict is a pure function over plain data (apply
      results, CRs, runtime-CRD list), with table-driven unit tests
      (label `unit`) like `baseline_verdict_test.go`.
- [ ] Proven to fail usefully: on a scratch branch, an app without
      `CreateNamespace` that needs its namespace, an unknown field, and a CR
      without CRD each fail with the app and object named; reverted.
- [ ] Passes for kind-helm, kind-olm, vind-helm and workload, each with its
      runtime-CRD list (kind-olm's may be long: that is the finding).
- [ ] Leaves no process, port or file behind; runs in a Lane.
