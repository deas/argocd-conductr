# 13 — Explain the path to production clusters

Status: needs-triage
Blocked by: none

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

- [ ] what "production" means here: the Workload Cluster stands in for it on
      kind;
- [ ] how a change gets there: commit on `wip` → Hub (`cluster-test`) →
      Kargo promotes to `stage/cluster-prod` → the production cluster's own
      Argo CD pulls it; and where `main` fits in (the release);
- [ ] how a production cluster is brought up and joins: the `workload` env
      and root-app template, the Kargo shard connecting back to the Hub, the
      Git Server it reads (GitHub rather than the Hub's Gitea);
- [ ] what changes beyond kind: its own sealed-secrets key, real load
      balancer and DNS, pinned rather than floating revisions, no
      throwaway credentials such as Gitea's chart defaults;
- [ ] what isn't done yet, with links to the Tickets: Kargo is a Trial,
      alerts don't leave the cluster, the `wip` → `main` flip (Ticket 04).

Docs only. It must match what the code does; check each claim against the
`workload` env, `tf/workload.tfvars`, `assets/kargo/manifest-kargo.yaml` and
`tools/squash-to-main`.

## Comments

2026-12-23: ADR 0002 changes the path this would explain: commit on `main`,
the Hub verifies, a promotion moves `stage/cluster-prod`, the production
cluster reads only that branch; the Release is `git push origin main`.
`tools/squash-to-main` goes with Ticket 14. Write this after Ticket 17, and
say that a real production cluster needs a long-lived Hub that reads GitHub
(ADR 0002, Direction).
