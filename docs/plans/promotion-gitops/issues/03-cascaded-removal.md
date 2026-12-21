# 03 — Proper cascaded removal

Status: wontfix — not needed on kind
Blocked by: none

Proper cascaded removal (Argo CD torn down last; likely involves OpenTofu).

## Comments

2026-12-20 — wontfix on kind: `make cluster-down` deletes the node then the state,
and removing apps cascades cleanly via `resources-finalizer` (verified when
loki, OCM and others came off the Hub). Reopen if vind or an external cluster
needs an ordered teardown.
