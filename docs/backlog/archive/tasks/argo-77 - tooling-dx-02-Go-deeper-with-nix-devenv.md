---
id: ARGO-77
title: 'tooling-dx 02: Go deeper with nix / devenv'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:09Z'
updated_date: '2027-01-01T12:12:19Z'
field_updated_at:
  content: '2027-01-01T12:12:19.107Z'
labels: []
milestone: m-12
dependencies: []
documentation:
  - docs/plans/tooling-dx/spec.md
type: task
ordinal: 77000
workflow_history:
  - at: '2027-01-01T12:12:09Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Go deeper with `nix` / `devenv` — maybe replace `mise`.

Status before the conversion: wontfix — mise is the single tool manager
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:19Z

---

2026-12-20 — wontfix: mise (`.tool-versions`) is what CI and `make install-tools`
use, so it stays the one tool manager. Retiring the nix flake is Ticket 06.

---
<!-- COMMENTS:END -->
