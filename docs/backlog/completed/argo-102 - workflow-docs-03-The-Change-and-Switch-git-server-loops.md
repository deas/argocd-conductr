---
id: ARGO-102
title: 'workflow-docs 03: The Change and Switch git server loops'
status: done
assignee: []
created_date: '2027-01-01T12:12:11Z'
updated_date: '2027-01-01T12:12:21Z'
field_updated_at:
  content: '2027-01-01T12:12:21.910Z'
labels: []
milestone: m-14
dependencies:
  - ARGO-101
documentation:
  - docs/plans/workflow-docs/spec.md
type: task
ordinal: 102000
workflow_history:
  - at: '2027-01-01T12:12:11Z'
    status: done
  - at: '2027-01-01T12:12:21Z'
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**What to build:** a reader can run the Change loop (edit, commit, push to
the Git server, Argo CD syncs, check the Baseline — on Gitea and on GitHub)
and switch a running Hub between Git servers from the workflow doc. Both
loops link to the README's "Choosing the Hub's git server" for the
mechanics instead of restating them. "fast loop" gives way to "Change loop"
in the README, the Makefile's help text and comments, and the Kargo
promotion doc (history in findings and Plans stays as written).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Both loops follow the spec's shape.
- [x] #2 No current doc or help text says "fast loop".
- [x] #3 The drift guard (01) passes.
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:21Z

---

2026-12-21 — Done. Change: `gitea-push` then `make test` (GitHub: `git
push origin wip`, picked up on Argo CD's next poll), with a short note on
what the push rewrites and seeds, and `set-gitops-rev` for following
another branch. Switch git server: `gitops-switch TO=…`, `gitea-hub`, and
`gitops-push` for another server. Both link to the README's *Choosing the
Hub's git server* for the mechanics. "fast loop" is gone from the README,
the Makefile, the Kargo promotion doc and AGENTS.md (whose line about
kind's past now says "quick test bed"); only the glossary's _Avoid_ keeps
it. The drift guard passes.

---
<!-- COMMENTS:END -->
