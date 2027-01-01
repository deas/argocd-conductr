---
id: ARGO-29
title: 'networking 03: cloud-provider-kind can miss a re-created Hub'
status: done
assignee: []
created_date: '2027-01-01T12:12:07Z'
updated_date: '2027-01-01T12:12:14Z'
field_updated_at:
  content: '2027-01-01T12:12:14.371Z'
labels: []
milestone: m-6
dependencies: []
documentation:
  - docs/plans/networking/spec.md
type: task
ordinal: 29000
workflow_history:
  - at: '2027-01-01T12:12:07Z'
    status: done
  - at: '2027-01-01T12:12:14Z'
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** after `make cluster-down` + `make cluster-up`, the Hub's
Gateway always gets its LoadBalancer IP, without a manual restart.

Seen on 2026-12-20: the long-running, shared `cloud-provider-kind` container
had served the Hub (17:01 UTC), lost its watch ("Unexpected EOF during watch
stream event decoding", 18:18 UTC) while another cluster came up, and never
picked up the re-created `argocd-conductr-helm`. The Gateway's Service stayed
`<pending>`, `gateway-api` stayed Progressing, and the Baseline timed out.
`docker restart cloud-provider-kind` fixed it at once. `tools/cloud-provider-kind`
only checks that the container runs, and it runs before the cluster exists.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A Hub rebuilt while the helper was already running gets its Gateway address within a few minutes, and the Baseline passes.
- [x] #2 Other users' clusters on the same Docker daemon are not disrupted (the helper is shared).
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:14Z

---

2026-12-20 — Options to weigh: `cluster-up` waits for the Gateway address
after the apply and restarts the helper once if it stays pending; or run a
helper per cluster.

2026-12-20 — Done. `make cluster-up` and `cluster-workload-up` run
`tools/cloud-provider-kind <cluster>` after the apply: a helper that started
before that cluster's node existed is restarted once. Its load balancers are
containers of their own, so other clusters keep their addresses through the
restart. Verified live: Hub rebuilt with the helper already running →
"restarted, it predates cluster argocd-conductr-helm", the Gateway got
172.18.0.7, and the Baseline passed with no manual step.

---
<!-- COMMENTS:END -->
