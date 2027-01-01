---
id: ARGO-54
title: 'promotion-gitops 02: Try argocd-diff-preview'
status: needs-human
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.510Z'
labels: []
milestone: m-10
dependencies: []
documentation:
  - docs/plans/promotion-gitops/spec.md
type: task
ordinal: 54000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: needs-human
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Try [argocd-diff-preview](https://github.com/dag-andersen/argocd-diff-preview).
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Triaged: the PR-time layer after `tools/validate.sh` — render the
per-app diff between the PR branch and `wip` in GitHub Actions.

---
<!-- COMMENTS:END -->

## Questions & answers

<!-- SECTION:QUESTIONS:BEGIN -->
### Q1

Asked 2027-01-01T12:12:16Z by @claude

> Do you want argocd-diff-preview tried in GitHub Actions? `wip` is gone, so it would show the difference between a pull request and `main`.
<!-- SECTION:QUESTIONS:END -->
