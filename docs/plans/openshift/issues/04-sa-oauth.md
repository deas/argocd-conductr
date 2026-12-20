# 04 — Service-account-based OAuth on OpenShift

Status: ready-for-human
Blocked by: none

Service-account-based OAuth on OpenShift — [Red Hat blog](https://cloud.redhat.com/blog/openshift-authentication-integration-with-argocd), [Dex connector](https://dexidp.io/docs/connectors/openshift).

## Comments

2026-12-20 — Needs a `crc` cluster; OpenShift is a Target Platform outside the
Baseline.

2026-12-20 — From a removed `TODO` (`tooling-dx` Ticket 04):
`assets/create-argocd-openshift-auth-patch.sh` (run by
`make argocd-patch-openshift-auth`) should probably become a helm hook.
