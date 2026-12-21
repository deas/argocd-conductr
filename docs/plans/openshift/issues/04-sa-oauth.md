# 04 — Service-account-based OAuth on OpenShift

Status: wontfix — parked
Blocked by: none

Service-account-based OAuth on OpenShift — [Red Hat blog](https://cloud.redhat.com/blog/openshift-authentication-integration-with-argocd), [Dex connector](https://dexidp.io/docs/connectors/openshift).

## Comments

2026-12-20 — Needs a `crc` cluster; OpenShift is a Target Platform outside the
Baseline.

2026-12-20 — From a removed `TODO` (`tooling-dx` Ticket 04):
`assets/create-argocd-openshift-auth-patch.sh` (run by
`make argocd-patch-openshift-auth`) should probably become a helm hook.

2026-12-21 — Parked by a human: OpenShift is a secondary Target Platform now
(full cluster rebuild cycles are too slow). Reopen with `ready-for-human`
if OpenShift becomes a primary target again.
