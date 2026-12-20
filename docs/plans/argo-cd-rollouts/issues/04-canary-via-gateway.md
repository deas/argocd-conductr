# 04 — Canary traffic through the hub Gateway

Status: ready-for-human
Blocked by: 02

Shift the `orders` canary's traffic with the Gateway API instead of pod counts:
the Rollouts Gateway API traffic-router plugin weights an HTTPRoute on the
`hub` Gateway between a stable and a canary Service.

## Comments

2026-12-20 — Split out of 02. vind has no Gateway API and must not need one
for this (it is experimental; keep what it demands small), yet it renders
`orders-test` from the same `rendered` branch. Solve that first: e.g. a
Gateway-routed canary only in a stage vind does not run, or a per-cluster
choice outside the Rendered Config.
