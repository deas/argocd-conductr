# 03 — cloud-provider-kind can miss a re-created Hub

Status: ready-for-agent
Blocked by: none

**What to build:** after `make cluster-down` + `make cluster-up`, the Hub's
Gateway always gets its LoadBalancer IP, without a manual restart.

Seen on 2026-12-20: the long-running, shared `cloud-provider-kind` container
had served the Hub (17:01 UTC), lost its watch ("Unexpected EOF during watch
stream event decoding", 18:18 UTC) while another cluster came up, and never
picked up the re-created `argocd-conductr-helm`. The Gateway's Service stayed
`<pending>`, `gateway-api` stayed Progressing, and the Baseline timed out.
`docker restart cloud-provider-kind` fixed it at once. `tools/cloud-provider-kind`
only checks that the container runs, and it runs before the cluster exists.

- [ ] A Hub rebuilt while the helper was already running gets its Gateway
      address within a few minutes, and the Baseline passes.
- [ ] Other users' clusters on the same Docker daemon are not disrupted (the
      helper is shared).

## Comments

2026-12-20 — Options to weigh: `cluster-up` waits for the Gateway address
after the apply and restarts the helper once if it stays pending; or run a
helper per cluster.
