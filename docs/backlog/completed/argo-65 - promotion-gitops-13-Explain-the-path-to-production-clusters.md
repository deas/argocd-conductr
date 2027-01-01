---
id: ARGO-65
title: 'promotion-gitops 13: Explain the path to production clusters'
status: done
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:17Z'
field_updated_at:
  content: '2027-01-01T12:12:17.744Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 65000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: done
  - at: '2027-01-01T12:12:17Z'
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**Why:** the README's primary goal is a fast feedback cycle "from a change
on localhost up to production via promotion", but nothing explains how a
change, or a cluster, gets to production. The pieces exist in different
places:

- the Workload Cluster: a second kind cluster that pulls
  `stage/cluster-prod` with its own slim Argo CD (`envs/workload`,
  `docs/kargo-promotion.md`, "Whole-env promotion between clusters");
- Kargo promotion, `cluster-test` → `cluster-prod` and the per-app `test` →
  `prod` stages, which is still a Trial (ADR 0001);
- `main`, which is squash-only via `make squash-to-main` and flips the
  Tracked Branch to `main` (Ticket 12);
- the sealed-secrets key, optional on kind since tooling-dx 13, which a
  production cluster would bring itself.

A reader can't tell from the docs which of these a real production cluster
would use, or what changes beyond kind.

**What:** a short user-facing section, in the README or as its own doc
linked from "How it works", that explains:

Docs only. It must match what the code does; check each claim against the
`workload` env, `tf/workload.tfvars` and `assets/kargo/manifest-kargo.yaml`.
Its home is a short section in the README's "How it works", or its own doc
linked from it. It links to `docs/kargo-promotion.md` for the mechanics,
which Ticket 17 rewrites for the one pipeline, rather than repeating them.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 what "production" means here: the Workload Cluster stands in for it on kind;
- [x] #2 how a change gets there: commit on `main` → `make gitea-push` → the Hub (the first Stage) verifies it → the Release (`git push origin main`) → Kargo moves the Gate `stage/cluster-prod` → the production cluster's own Argo CD pulls it;
- [x] #3 how a production cluster is brought up and joins: the `workload` env and root-app template, the Kargo shard connecting back to the Hub, the Git Server it reads (GitHub rather than the Hub's Gitea);
- [x] #4 what changes beyond kind: its own sealed-secrets key, real load balancer and DNS, pinned rather than floating revisions, no throwaway credentials such as Gitea's chart defaults;
- [x] #5 what isn't done yet, with links to the Tickets: Kargo is a Trial, alerts don't leave the cluster, GitHub's machine-owned branches (Ticket 18).
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:17Z

---

2026-12-23: ADR 0002 changes the path this would explain: commit on `main`,
the Hub verifies, a promotion moves `stage/cluster-prod`, the production
cluster reads only that branch; the Release is `git push origin main`.
`tools/squash-to-main` goes with Ticket 14. Write this after Ticket 17, and
say that a real production cluster needs a long-lived Hub that reads GitHub
(ADR 0002, Direction).

2026-12-23 (triage): `ready-for-agent`, blocked by 17. Docs only, so an
agent can write it once the one pipeline exists. The What above now follows
ADR 0002 (`main` only since Ticket 14; `squash-to-main` is gone). Until
then the pieces are ADR 0002, `docs/workflow.md` (Change, Release,
Promote), README "How it works" and "Choosing the Hub's git server", and
`docs/kargo-promotion.md` for the pipelines that still run.

2026-12-24: done, as its own doc, `docs/path-to-production.md`, linked from
the README's "How it works" (step 5) and `docs/workflow.md`'s Promote loop.
Checked against `envs/workload`, `tf/workload.tfvars` and
`assets/kargo/manifest-kargo.yaml`. Two deviations from the What above: the
Release is not a step before the Gate moves, because on kind the Warehouse
watches the Hub's Gitea; the doc says where it would sit with a Hub that
reads GitHub. Chart versions were already pinned, so "pinned rather than
floating" became images pinned by digest. Added: the Workload Cluster runs
no Sealed Secrets and no monitoring. The Why above is from before Tickets 14
and 16 (`squash-to-main` and the per-app stages are gone).

---
<!-- COMMENTS:END -->
