# 02 — Kyverno replaces Gatekeeper on the helm flavors

Status: ready-for-agent
Blocked by: none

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

- [ ] Kyverno is an element of `appset-infra-helm.yaml` in `kind-helm` and
      `vind-helm`, with a pinned current chart version (check: the sibling
      used chart 3.10.0, Kyverno v1.20.0), deployed on every cold rebuild.
      Its values live in `apps/infra/kyverno`.
- [ ] `gatekeeper` and `gatekeeper-library` leave the `kind-helm` and
      `vind-helm` appsets. `kind-olm` keeps both, and `make gator-verify`
      keeps checking `gatekeeper-library` for it.
- [ ] A separate `kyverno-policies` app, a Kustomize `base/` + `envs/kind/`
      in `apps/infra/kyverno-policies`, is an element of
      `appset-infra-misc.yaml` tracking `wip`, like `gatekeeper-library`.
      It holds only the CEL policy types.
- [ ] The policies, scoped to `orders-test` and `orders-prod` (by a
      namespace label set through the `rendered-apps` ApplicationSet, or by
      name; read `docs/adr/0001-stage-propagation.md` before touching
      `envs/`):
      - `restrict-images` (Deny): images come from an allow-list that
        includes `docker.io/kostiscodefresh/`, are pinned, and are not
        `:latest`;
      - `require-requests` (Audit): containers set resource requests;
      - `pod-defaults` (mutate pods, not Deployments, so it does not fight
        Argo CD's diff): `app.kubernetes.io/part-of` and requests where
        missing;
      - `orders-namespace` (generate, synchronized): a default-deny ingress
        `NetworkPolicy` and a `ResourceQuota`, which orders must still fit.
- [ ] Cluster-wide, a Deny policy keeps Gatekeeper's one rule: no images
      from `k8s.gcr.io`.
- [ ] Prometheus scrapes Kyverno's controllers (`ServiceMonitor`), and the
      chart's Grafana dashboard runs as a `GrafanaDashboard` CR. Audit-mode
      reports raise no alerts.
- [ ] Shift left: the Kyverno CLI is pinned in `.tool-versions`. A `make`
      target runs the Deny policies against the rendered manifests of the
      guarded apps. It joins the Static checks in `docs/workflow.md` and
      CI, in the same commit that adds it.
- [ ] `make rehearsal` passes for `kind-helm` and `kind-olm`.
- [ ] After a cold Hub rebuild, Kyverno and `kyverno-policies` are
      Synced/Healthy, no Gatekeeper is left on the Hub, and `make test`
      passes.
- [ ] Through git: a commit giving orders a `:latest` image is denied, the
      `orders-test` app fails, and its revert recovers it. The static check
      reports the same violation before the push.
- [ ] Deleting the generated `ResourceQuota` in `orders-test` brings it
      back.
- [ ] `make kargo-demo` still promotes through `test` and `prod`.
- [ ] README names Kyverno for the helm flavors and Gatekeeper for
      `kind-olm`.

## Comments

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
