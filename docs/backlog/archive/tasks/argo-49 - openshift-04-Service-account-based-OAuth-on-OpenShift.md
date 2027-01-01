---
id: ARGO-49
title: 'openshift 04: Service-account-based OAuth on OpenShift'
status: ready-for-agent
assignee: []
created_date: '2027-01-01T12:12:08Z'
updated_date: '2027-01-01T12:12:16Z'
field_updated_at:
  content: '2027-01-01T12:12:16.089Z'
labels: []
milestone: m-9
dependencies: []
documentation:
  - docs/plans/openshift/spec.md
type: task
ordinal: 49000
workflow_history:
  - at: '2027-01-01T12:12:08Z'
    status: ready-for-agent
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Service-account-based OAuth on OpenShift — [Red Hat blog](https://cloud.redhat.com/blog/openshift-authentication-integration-with-argocd), [Dex connector](https://dexidp.io/docs/connectors/openshift).

Status before the conversion: wontfix — parked
<!-- SECTION:DESCRIPTION:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: before the conversion
created: 2027-01-01T12:12:16Z

---

2026-12-20 — Needs a `crc` cluster; OpenShift is a Target Platform outside the
Baseline.

2026-12-20 — From a removed `TODO` (`tooling-dx` Ticket 04):
`assets/create-argocd-openshift-auth-patch.sh` (run by
`make argocd-patch-openshift-auth`) should probably become a helm hook.

2026-12-21 — Parked by a human: OpenShift is a secondary Target Platform now
(full cluster rebuild cycles are too slow). Reopen with `ready-for-human`
if OpenShift becomes a primary target again.

---
<!-- COMMENTS:END -->
