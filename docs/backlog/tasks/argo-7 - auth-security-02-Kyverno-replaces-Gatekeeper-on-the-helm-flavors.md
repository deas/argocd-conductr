---
id: ARGO-7
title: 'auth-security 02: Kyverno replaces Gatekeeper on the helm flavors'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:06Z'
updated_date: '2027-01-01T12:15:10Z'
field_updated_at:
  content: '2027-01-01T12:15:10.469Z'
labels: []
milestone: m-1
dependencies: []
references:
  - https://github.com/deas/argocd-conductr/commit/5d4748a
documentation:
  - docs/plans/auth-security/spec.md
type: task
ordinal: 7000
workflow_history:
  - at: '2027-01-01T12:12:06Z'
    status: needs-human
  - at: '2027-01-01T12:12:12Z'
    checked: {ac: [1, 2, 3, 4, 5, 6, 7, 8, 13]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** on `kind-helm` (the Hub) and `vind-helm`, Kyverno is the
admission policy engine instead of Gatekeeper. It guards the orders
namespaces with validate, mutate and generate policies ported from the
sibling repo's finished Kyverno Trial, and a static check catches a
violating manifest before it is pushed. `kind-olm` keeps Gatekeeper.

Gatekeeper on the Hub carries a single constraint today (no images from
`k8s.gcr.io`), and the Baseline does not check it. The sibling
`flux-conductr` proved Kyverno v1.20 with the CEL policy types
(`policies.kyverno.io/v1`; `ClusterPolicy` is deprecated in 1.20) in its
ticket auth-security 03. Its policies, notes and evidence are the starting
point: `~/projects/flux-conductr/apps/infra/kyverno-policies` and
`docs/plans/auth-security/issues/03-kyverno.md` there.

Out of scope: `kind-olm` (keeps Gatekeeper and `gatekeeper-library`), the
Workload Cluster, Flux's tenant lock-down (it has no Argo CD equivalent
worth porting), image signature checks for the orders image (it is not
signed), and a Ginkgo spec.

Status before the conversion: in progress — built and checked statically; the proofs on the Hub (Main checkout) remain
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Kyverno is an element of `appset-infra-helm.yaml` in `kind-helm` and `vind-helm`, with a pinned current chart version (check: the sibling used chart 3.10.0, Kyverno v1.20.0), deployed on every cold rebuild. Its values live in `apps/infra/kyverno`.
- [x] #2 `gatekeeper` and `gatekeeper-library` leave the `kind-helm` and `vind-helm` appsets. `kind-olm` keeps both, and `make gator-verify` keeps checking `gatekeeper-library` for it.
- [x] #3 A separate `kyverno-policies` app, a Kustomize `base/` + `envs/kind/` in `apps/infra/kyverno-policies`, is an element of `appset-infra-misc.yaml` tracking `wip`, like `gatekeeper-library`. It holds only the CEL policy types.
- [x] #4 The policies, scoped to `orders-test` and `orders-prod` (by a namespace label set through the `rendered-apps` ApplicationSet, or by name; read `docs/adr/0001-stage-propagation.md` before touching `envs/`): - `restrict-images` (Deny): images come from an allow-list that includes `docker.io/kostiscodefresh/`, are pinned, and are not `:latest`; - `require-requests` (Audit): containers set resource requests; - `pod-defaults` (mutate pods, not Deployments, so it does not fight Argo CD's diff): `app.kubernetes.io/part-of` and requests where missing; - `orders-namespace` (generate, synchronized): a default-deny ingress `NetworkPolicy` and a `ResourceQuota`, which orders must still fit.
- [x] #5 Cluster-wide, a Deny policy keeps Gatekeeper's one rule: no images from `k8s.gcr.io`.
- [x] #6 Prometheus scrapes Kyverno's controllers (`ServiceMonitor`), and the chart's Grafana dashboard runs as a `GrafanaDashboard` CR. Audit-mode reports raise no alerts.
- [x] #7 Shift left: the Kyverno CLI is pinned in `.tool-versions`. A `make` target runs the Deny policies against the rendered manifests of the guarded apps. It joins the Static checks in `docs/workflow.md` and CI, in the same commit that adds it.
- [x] #8 `make rehearsal` passes for `kind-helm` and `kind-olm`.
- [ ] #9 After a cold Hub rebuild, Kyverno and `kyverno-policies` are Synced/Healthy, no Gatekeeper is left on the Hub, and `make test` passes.
- [ ] #10 Through git: a commit giving orders a `:latest` image is denied, the `orders-test` app fails, and its revert recovers it. The static check reports the same violation before the push.
- [ ] #11 Deleting the generated `ResourceQuota` in `orders-test` brings it back.
- [ ] #12 `make kargo-demo` still promotes through `test` and `prod`.
- [x] #13 README names Kyverno for the helm flavors and Gatekeeper for `kind-olm`.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:12Z

---

2026-12-22 — Filed with the human: Kyverno on the non-OLM flavors, Gatekeeper
stays on `kind-olm` only; policies ported from flux-conductr's auth-security
03. `vind-helm` follows `kind-helm` because it is defined as `kind-helm`
minus cilium (docs/vind.md); it is checked statically only. This is a
deliberate split between the flavors, against the usual "kind-olm in step"
rule (AGENTS.md).

2026-12-22 — The shift-left policy check reads the per-app render directory
that `tools/validate.sh` leaves (sync-rehearsal 01) instead of rendering on
its own; the Sync Rehearsal deliberately evaluates no admission policies.

2026-12-22 — From flux-conductr (auth-security 04, proven there): removing
Kyverno from a running cluster left its 10 self-registered admission
webhooks and 20 CRDs behind. The chart's webhooksCleanup hook did not run,
most likely because the `kyverno` namespace was pruned together with the
release. Ordinary objects are still admitted (the webhooks only match
Kyverno's own kinds and objects labelled `generate.kyverno.io/policy-name`).
Argo CD's prune may do the same here, so this Ticket should also prove a
removal: take Kyverno out of the appset on a running Hub, check the
Baseline still holds, and say how the leftover webhooks and CRDs go (or
why they may stay).

2026-12-22 — `tools/validate.sh` is now `tools/render-env.sh`, which only
renders (sync-rehearsal 03); the render directory is unchanged.

2026-12-22 — Built in a worktree. Kyverno chart 3.10.0 (v1.20.0, current, the
sibling's pin) replaces `gatekeeper` in the kind-helm and vind-helm
`infra-helm` appsets, and `kyverno-policies` replaces `gatekeeper-library`
in their `infra-misc`; kind-olm is unchanged. Both are marked Trials.
- Scope is by namespace name (`kubernetes.io/metadata.name` in
  `orders-test`, `orders-prod`), so `envs/` and the stage ADR are untouched.
  Nothing routes into orders from outside its namespace, so the generated
  default-deny ingress breaks no traffic.
- `disallow-k8s-gcr-io` is cluster-wide with `failurePolicy: Ignore`, so an
  unready Kyverno never blocks the Hub's own pods.
- The chart's own options give the four ServiceMonitors and the
  GrafanaDashboard (from its ConfigMap, next to the Hub's Grafana); it ships
  no PrometheusRules, so Audit results raise no alerts.
- `make policy-check` (`tools/policy-check`, Kyverno CLI 1.20.0 in
  `.tool-versions`) renders the Hub's Env and runs the Deny policies against
  all of it: 60 checks pass. Planted and reverted: a `k8s.gcr.io/...:latest`
  image on orders failed both rules in both stages; an allowed image at
  `:latest` failed `restrict-images` with its message. In the Pull Request
  workflow, after `gator-verify`, which stays for kind-olm.
- The Sync Rehearsal passes for kind-helm, vind-helm and kind-olm; the helm
  flavors' runtime-CRD lists (the Gatekeeper constraint) are gone.
- Kyverno joins `test/shared-components.yaml`; `make shared-pins` passes.

Left for the Hub, in the Main checkout: the cold rebuild, denial through
git, the ResourceQuota coming back, `make kargo-demo`, and the removal
proof. Watch for, on the first sync: Argo CD drift on Kyverno's
aggregated ClusterRoles, and what Gatekeeper leaves when its app is pruned
from a running Hub (its constraint CRD is created at runtime, so the prune
won't remove it).

---

author: @claude
created: 2027-01-01T12:15:10Z

---

Converted on 2027-01-01. Since this was written, `orders-test` and `orders-prod` became one namespace, `orders`, and `make kargo-demo` went with the per-app pipeline (ADR 0002). Criteria 10 to 12 need rewording before they are run.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:12Z by @claude

> Kyverno is built and checked statically; four proofs on the running Hub are open (criteria 9 to 12), and so is the removal proof from the comments. May an agent run them from the Main checkout? That includes a cold rebuild of the Hub.
<!-- SECTION:QUESTIONS:END -->
