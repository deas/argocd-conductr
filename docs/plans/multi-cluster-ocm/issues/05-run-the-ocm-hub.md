# 05 — Run the OCM hub, so the policy framework can run

Status: needs-triage
Blocked by: none

**What to build:** a `ClusterManager` on the Hub (and kind-olm), so the OCM
hub's APIs exist (`ManagedCluster`, placements, ManifestWork) and
`ocm-policy-framework` can run - still with no managed cluster.

Found in 04: the policy propagator exits with "no matches for kind
ManagedCluster" without the hub's APIs, so 04 left `ocm-policy-framework` off
the appsets. Its kustomization already brings its namespace and a
cert-manager webhook cert (OpenShift's service CA would issue it).

To decide first:

- kind-olm runs two cluster-manager operators, as before the parking: the
  OLM Subscription (v1.3.1, the catalog's newest, 3 replicas in
  `openshift-operators`) and the local `registration-operator-hub` chart
  (v1.4.0 since 06, in `open-cluster-management`). Idle that is harmless; with a `ClusterManager`
  both would reconcile it. Keep one (olm-operators 02 asked why OLM needed
  the chart).
- The chart can create the `ClusterManager` itself (`clusterManager.create`,
  off for the empty state); `apps/infra/cluster-manager` holds another one,
  still pinned to OCM v0.15.1. Keep one.
- The chart's copy leaves out its `crds/` (the ClusterManager CRD): kind-olm's
  Subscription owns it, the Hub has none yet.
- The old appset note says cluster-manager "does not play nice with single
  cluster kind" - unverified.
