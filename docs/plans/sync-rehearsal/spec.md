# Sync Rehearsal and nightly cold rebuild

Status: ready-for-agent

## Problem Statement

A change proves itself only on the Hub: the Change loop is done when the
Baseline holds, and a Baseline is what a *cold* rebuild reaches by itself.
The checks that run before that — `tools/validate.sh` (render + kubeconform),
the unit tests, promtool, gator — are purely static, and they have reached
their limit. Of the ~30 fix commits from 2026-11-15 to 2026-12-22, almost
none would have failed kubeconform. Some failed because the API server
refused them (a namespace no app creates, `e4068e8`; an expired
`initialCerts` entry, `d536f6e`). Most failed only at runtime
(readiness ordering, kernel/BPF, volume locks, alerts on components kind does
not run). All of them surfaced after a slow cold rebuild, and only when
someone remembered to start one.

kubeconform also skips CRs it has no schema for (`-ignore-missing-schemas`),
so "validate.sh passed" says nothing about them.

## Solution

Two layers, each moving a class of Baseline breaks earlier:

1. **Sync Rehearsal** (`CONTEXT.md`): apply everything an Env's Argo CD
   apps deploy, the way Argo CD would sync them from scratch, to a throwaway
   API server with no controllers. It runs in worktrees, in CI for every Env,
   and gates `make gitea-push` for the Hub's Env. It replaces kubeconform.
   It catches what the API server refuses; it is never evidence that the
   Baseline holds.
2. **Nightly cold rebuild**: an unattended `systemd --user` timer rebuilds
   the Hub from the Main checkout's `wip` at 03:00 and runs the Baseline
   check, so runtime breaks surface within a day of their commit. It is on
   trial: kept or dropped after two weeks of nights.

## Decisions (from the 2026-12-22 grilling session)

- **Throwaway API server only** (envtest's kube-apiserver + etcd, pinned
  through mise): no kind, no tofu, no fixed name, port or `/tmp` path, no
  Argo CD, nothing left behind. That keeps it worktree-safe and fit for CI, and
  needs no sealed key.
- **Applied the way Argo CD would**, one API server per Env: every rendered
  CRD first; then namespaces only for apps whose sync options carry
  `CreateNamespace=true`; then every app's objects with server-side apply
  and `fieldValidation=Strict`, for real (not `--dry-run`), so later objects
  see earlier ones. No sync waves: with no controllers running, the order
  changes nothing beyond CRDs and namespaces.
- **CRDs registered at runtime are named, never skipped.** A CR whose CRD
  is in no render fails unless the Env's checked-in runtime-CRD list names
  it, with the reason (e.g. `cilium.io/TracingPolicy`: registered by the
  Tetragon operator). Such CRs are reported "not checked". A list entry
  nothing uses also fails, so the list cannot grow into an allow-list.
- **Coverage is the working tree**, for every Env (kind-helm, kind-olm,
  vind-helm, workload) and every source it syncs. Sources that track a
  promotion branch (`rendered`, `stage/cluster-*`) are rendered from this
  commit's `apps/apps/<app>` overlays: the question is whether this commit
  will sync, not whether the branches do today.
- **One renderer.** `tools/validate.sh` keeps rendering and leaves each
  app's render plus its sync options in a directory the caller names. The
  Rehearsal (a Ginkgo spec, label `rehearsal`) and the auth-security 02
  policy check read that directory; neither renders on its own. Admission
  policies stay out of the Rehearsal (no controllers, and the engine differs
  per flavor).
- **kubeconform retires** in the same change that makes CI rehearse every
  Env, taking the CRD catalog and `-ignore-missing-schemas` with it.
- **Gate:** CI requires the Rehearsal for every Env. `make gitea-push`
  refuses to push when the Rehearsal of the Hub's Env (`ARGO_HELM_ENV`)
  fails; `REHEARSAL=skip` overrides it for breaks the Rehearsal cannot
  model.
- **Nightly rebuild** runs only when the Main checkout is clean and on
  `wip`; otherwise it records "skipped" and why — never a pass. It writes a
  one-line verdict (pass / fail with the Baseline's report / skipped) to a
  gitignored file; `make nightly-status` prints it, and `make cluster-up`
  and `make test` warn when the last night failed or was skipped. The state,
  tfvars and sealed key never leave the Main checkout.

## Out of Scope

- Admission-policy evaluation (auth-security 02 owns it, on the shared
  render).
- A Hub in GitHub Actions (ci-testing 01 stays `wontfix`; the sealed key
  stays out of GitHub).
- A faster cold rebuild (stays in the Backlog: keep the kind node, remove
  what Argo CD installed).
- shellcheck for `tools/`, `gofmt`: cheap, but not about slow feedback.
- A Baseline for any cluster other than the Hub.
