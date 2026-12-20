# Backlog

Loose ends that are not Tickets yet, and the Tickets that wait on a human.
A human closes an item: deletes it, or turns it into a Ticket under
[`plans/`](./plans) and links it here until it is done. See
[`agents/issue-tracker.md`](./agents/issue-tracker.md).

## Loose ends

Cold starts and images (moved from the README):

- [ ] Rebuild a cluster from cached images: remove everything Argo CD
      installed but keep the kind node, so the next sync pulls nothing.
- [ ] Try kind's [local registry](https://kind.sigs.k8s.io/docs/user/local-registry/)
      and `kind load` for images we build ourselves.
- [ ] Verify the registry-cache example in `tf/sample.tfvars` on the
      containerd 2.x of current kind node images: it uses the legacy
      `registry.mirrors` syntax. A `registry:2` proxies only one registry
      per instance ([pull-through caches on kind](https://maelvls.dev/docker-proxy-registry-kind/)).

kind-olm:

- [ ] kind-olm publishes Argo CD on the fixed host port 11080
      (`extra_port_mappings` in `tf/terraform-batman.tfvars`, NodePort
      31080), not on a port picked per checkout like the Hub
      (`publish_argocd`); two copies of the repo on one machine collide.

Repo hygiene:

- [ ] `tf/cilium-values.yaml` is read by nothing in `tf/` (cilium is
      bootstrapped from the env's `appset-infra-helm.yaml`): delete it, or
      say what it is for.
- [ ] The `rendered/` tree on `wip` is a stale seed; the live Rendered
      Configs are on the `rendered` branch and nothing reads this copy.
      Delete it?

## Tickets waiting on a human

Status `ready-for-human` (or claimed by a human) on 2026-12-20; each Ticket
holds its own status and decisions.

- argo-cd-rollouts:
  [01 Re-enable Rollouts UI](./plans/argo-cd-rollouts/issues/01-reenable-rollouts-ui.md),
  [03 RBAC / multi-tenancy](./plans/argo-cd-rollouts/issues/03-rbac-multitenancy.md),
  [04 Canary through the hub Gateway](./plans/argo-cd-rollouts/issues/04-canary-via-gateway.md),
  [05 Blue-green](./plans/argo-cd-rollouts/issues/05-blue-green.md) (tbd)
- auth-security:
  [01 Keycloak + SSO](./plans/auth-security/issues/01-keycloak-sso.md)
- experiments:
  [01 kro](./plans/experiments/issues/01-try-kro.md),
  [02 Crossplane](./plans/experiments/issues/02-crossplane.md),
  [04 Chaos demo](./plans/experiments/issues/04-chaos-demo.md),
  [05 Flux spike](./plans/experiments/issues/05-flux-spike.md)
- multi-cluster-ocm:
  [05 Run the OCM hub](./plans/multi-cluster-ocm/issues/05-run-the-ocm-hub.md) (needs triage)
- observability:
  [03 Notifications to Slack / Matrix](./plans/observability/issues/03-notifications-slack-matrix.md),
  [04 Tracing + OpenTelemetry](./plans/observability/issues/04-tracing-otel.md),
  [05 More Grafana dashboards](./plans/observability/issues/05-more-grafana-dashboards.md),
  [06 Logs pipeline](./plans/observability/issues/06-logs-pipeline.md)
- openshift:
  [01 Ad hoc tasks](./plans/openshift/issues/01-adhoc-task-smart-branching.md),
  [02 Naming / namespaces](./plans/openshift/issues/02-harmonization-naming-namespaces.md),
  [03 Proxy, pull secrets, certs, IDP](./plans/openshift/issues/03-proxy-pullsecrets-certs-idp.md),
  [04 SA-based OAuth](./plans/openshift/issues/04-sa-oauth.md),
  [05 Console plugin](./plans/openshift/issues/05-console-plugin.md),
  [06 IPv6 with crc / kvm](./plans/openshift/issues/06-ipv6-crc-kvm.md),
  [07 Monitoring chart's OpenShift branches](./plans/openshift/issues/07-monitoring-chart-openshift-branches.md)
- promotion-gitops:
  [01 Kargo](./plans/promotion-gitops/issues/01-kargo.md) (claimed, an Experiment),
  [02 argocd-diff-preview](./plans/promotion-gitops/issues/02-argocd-diff-preview.md),
  [04 `main` as the tracked branch](./plans/promotion-gitops/issues/04-flip-wip-to-main.md)
- tooling-dx:
  [07 Dependabot alert](./plans/tooling-dx/issues/07-dependabot-alert.md) (left open on purpose)
