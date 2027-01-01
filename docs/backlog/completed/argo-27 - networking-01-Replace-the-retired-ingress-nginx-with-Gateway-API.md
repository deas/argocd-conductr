---
id: ARGO-27
title: 'networking 01: Replace the retired ingress-nginx with Gateway API'
status: done
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.208Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/networking/spec.md
type: task
ordinal: 27000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
ingress-nginx was retired upstream (March 2026) and gets no more fixes. Move
the Hub's ingress to Gateway API:

- first candidate: Cilium's built-in Gateway API implementation (Cilium is
  already Core, so no new component); fallback: Contour;
- `cloud-provider-kind` gives the Gateway a real LoadBalancer IP on kind (the
  Hub has no LoadBalancer today: ingress-nginx is a NodePort Service);
- move the existing Ingresses (orders, Argo CD, …) to HTTPRoutes, then take
  ingress-nginx off the Hub (and off the Workload Cluster, `envs/workload`).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — Merged from the old Tickets 01 ("Replace MetalLB with
cloud-provider-kind" — MetalLB was never deployed) and 02 ("Evaluate
Contour").

2026-12-20 — Implemented, not yet serving traffic. ingress-nginx is gone (it
routed nothing: no Ingress existed on the Hub or the Workload Cluster).
cilium runs without kube-proxy (`kubeProxyReplacement`, the API-server host
in a per-cluster ConfigMap that OpenTofu writes) and with Gateway API on;
OpenTofu applies the vendored Gateway API v1.6.3 CRDs before cilium, and the
`gateway-api` app owns them and the `hub` Gateway. `make cluster-up` starts
cloud-provider-kind (`tools/cloud-provider-kind`, load balancers only), which
gives the Gateway its IP; cilium serves kube-proxy's healthz port (10256)
for its health checks. The Hub's Argo CD server has an HTTPRoute on it.
Rebuilt Hub: Baseline passes, Gateway Programmed, route Accepted.

Open: requests through the Gateway get a 503 after Envoy's 5s connect
timeout. Envoy reaches the backend from the node IP (the backend is on the
same node), the pod's SYN-ACK is handed to the host stack, but never reaches
Envoy's socket. `bpf.tproxy` did not change it. Matches the same-node case
of cilium/cilium#43236 (closed wontfix). kind clusters stay single-node, so
moving backends off Envoy's node is not an option.

2026-12-20 — Done with Envoy Gateway (the cilium path above is abandoned).
`envoy-gateway` (chart `gateway-helm` v1.10.0) brings the controller and the
Gateway API CRDs; `gateway-api` holds the `envoy-gateway` GatewayClass and
the `hub` Gateway, whose proxy Service gets its IP from cloud-provider-kind.
Argo CD answers through it (API and UI, HTTP 200). cilium keeps running
without kube-proxy, with its Gateway API and eBPF TPROXY off again, and
kube-prometheus-stack no longer scrapes or alerts on kube-proxy on kind.
OpenTofu forgets (does not delete) the CRDs it had bootstrapped. Also fixed:
the published Argo CD host port pointed at NodePort 31080 while the chart
used 30080. vind has no Gateway (no LoadBalancer there).

---
<!-- COMMENTS:END -->
