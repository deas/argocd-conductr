# 01 — Replace the retired ingress-nginx with Gateway API

Status: ready-for-human
Blocked by: none

ingress-nginx was retired upstream (March 2026) and gets no more fixes. Move
the Hub's ingress to Gateway API:

- first candidate: Cilium's built-in Gateway API implementation (Cilium is
  already Core, so no new component); fallback: Contour;
- `cloud-provider-kind` gives the Gateway a real LoadBalancer IP on kind (the
  Hub has no LoadBalancer today: ingress-nginx is a NodePort Service);
- move the existing Ingresses (orders, Argo CD, …) to HTTPRoutes, then take
  ingress-nginx off the Hub (and off the Workload Cluster, `envs/workload`).

## Comments

2026-12-20 — Merged from the old Tickets 01 ("Replace MetalLB with
cloud-provider-kind" — MetalLB was never deployed) and 02 ("Evaluate
Contour").
