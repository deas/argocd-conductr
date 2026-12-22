# 03 — CI rehearses every Env; kubeconform retires

Status: ready-for-agent
Blocked by: 02

Spec: [sync-rehearsal](../spec.md). Lane-safe.

**What to build:** CI runs the Sync Rehearsal for kind-helm, kind-olm,
vind-helm and workload in place of kubeconform, in one change so no gap
opens.

- [ ] The `test` workflow rehearses all four Envs; a failure fails the job.
- [ ] kubeconform, the CRD catalog URL and `-ignore-missing-schemas` are
      gone from `validate.sh` and `.tool-versions`; `validate.sh` only
      renders (renamed if that reads better, with every caller and doc
      updated).
- [ ] `docs/workflow.md` (Static checks), AGENTS.md (what a Lane runs) and
      README name the Rehearsal instead of kubeconform, in the same commit.
- [ ] CI passes on the change.
