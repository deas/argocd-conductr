---
id: ARGO-62
title: 'promotion-gitops 10: Bootstrap picks the tracked branch; git names none'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:17Z'
field_updated_at:
  content: '2027-01-01T12:12:17.375Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 62000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** no file in git names the branch a cluster tracks.
Bootstrap chooses it once, and everything below the root app inherits it. A
`wip` → `main` merge then carries no branch names, and the same commit
runs unchanged on a `main` Hub, a `wip` Hub or a worktree's branch pushed to
Gitea. This makes ticket 04 a one-time flip rather than a merge ritual.

Today the branch is literal in about 25 `revision:`/`targetRevision:` lines
under `envs/`, in `envs/app-root.tmpl.yaml`, and in the Kargo Warehouses
(`assets/kargo/manifest-kargo.yaml`, `branch: wip`). `make set-gitops-rev`
seds them, and every merge between `wip` and `main` has to undo or redo
that.

### Target shape

- **tofu sets the root's revision.** `envs/app-root.tmpl.yaml` already gets
  `env` and `repo_url` through `templatefile` in `tf/main.tf`. Add
  `revision`, a tf variable set per var-file (hub, workload, vind, olm).
- **Children inherit it** from the root through one of the mechanisms below.
- **The root does not overwrite itself.** Either the self-managed
  `envs/<env>/app-root.yaml` goes (tofu owns the root), or its copy is
  templated the same way as the children.
- **Kargo:** `tools/kargo-setup` fills the Warehouse branch in, the way it
  already fills in `$GIT_REPO_URL` with `envsubst`.
- `make set-gitops-rev` goes, or becomes "re-point a running cluster's root".

### Decide first

Readers that must keep working, whatever the mechanism:

- `tf/main.tf` `yamldecode`s `envs/<env>/app-argo-cd.yaml` (chart version)
  and the cilium appset (`cilium_appset_path`).
- `tools/render-env.sh` reads the appsets with `yq` (the Sync Rehearsal's renderer).
- The appsets already use Argo CD go-templates (`{{ .targetRevision }}`),
  so a Helm chart would render them and they would need escaping.

Candidates:

1. **Helm chart for `envs/<env>`.** The root passes
   `helm.parameters: revision=$ARGOCD_APP_SOURCE_TARGET_REVISION` (Argo CD
   build-env substitution; confirm on the pinned version). It is idiomatic,
   but it collides with the appsets' `{{ }}`, and `yamldecode`/`yq` need the
   quoted form.
2. **Kustomize with inline patches on the root app.** The root (written by
   tofu) carries `spec.source.kustomize.patches` that set the revision. The
   files stay plain YAML, but the patches must reach list elements nested
   inside the appset generators, so they get verbose.
3. **Config Management Plugin (`envsubst`)** on `$ARGOCD_ENV_REVISION` or
   `$ARGOCD_APP_SOURCE_TARGET_REVISION`. The files stay plain YAML (`${...}`
   is a string), but it adds a sidecar to argo-cd on both flavors (helm
   chart and the operator's ArgoCD CR on kind-olm).

4. **Kustomize `replacements` (added 2026-12-22).** Each `envs/<env>` gets
   a `kustomization.yaml` with one ConfigMap marked
   `config.kubernetes.io/local-config: "true"` (never deployed) that holds
   the revision. `replacements` copy it into every
   `revision`/`targetRevision`/`branch` field, with `*` wildcards over the
   generator list items. The root app (written by tofu) carries one small
   patch that sets the ConfigMap's value. No sidecar, no `{{ }}` escaping,
   short patches, and the same ConfigMap could carry `repoURL` later. Not yet
   checked: that the kustomize bundled with the pinned Argo CD supports `*`
   in those field paths; without it this falls back to option 2.

The choice changes the bootstrap shape, so record it in
`docs/adr/0001-stage-propagation.md`.

`make set-gitops-repo` / `gitops-switch` have the same issue for `repoURL`.
That is out of scope here, but the chosen mechanism should be able to carry
it later.

Status before the conversion: needs-info — a human picks the mechanism (see "Decide first")
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A human picked the mechanism; the ADR records it.
- [ ] #2 `git grep -nE '(evision|branch): *"?(wip|main)"?$' -- envs assets/kargo` finds nothing.
- [ ] #3 The tf var-files set the revision. The Hub rebuilt from scratch with `revision = "wip"` passes `make test` (the Baseline).
- [ ] #4 `make rehearsal` passes for `kind-helm` and `kind-olm`, and `tofu plan` reads the chart and cilium versions as before.
- [ ] #5 Ticket 09's guard is narrowed to "no branch literal" (see there).
- [ ] #6 `tools/squash-to-main` (ticket 12) drops the branch switch: only `read-tree` and commit remain.
- [ ] #7 README, AGENTS.md and `docs/workflow.md` no longer tell anyone to run `make set-gitops-rev` for a branch move.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:17Z

---

2026-12-22: Option 4 added. An agent recommended it; the human left the
decision open, so the Ticket stays `needs-info`.

2026-12-23: ADR 0002 decision 1 leaves this without a problem to solve. Git
names `main` on every branch, and a working branch reaches the Hub through
Gitea as `main`, so no mechanism is needed. The one remnant, the revision
of the root app OpenTofu writes, is a variable per var-file in Ticket 17.
`wontfix` is a human's to set.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:17Z by @claude

> ADR 0002 leaves this nothing to solve, because git names `main` on every branch. May it be dropped?
<!-- SECTION:QUESTIONS:END -->
