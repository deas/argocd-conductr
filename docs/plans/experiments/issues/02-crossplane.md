# 02 — Crossplane

Status: ready-for-human
Blocked by: none

Crossplane.

## Comments

2026-12-20 — Goal: one Composition on the Hub (e.g. via provider-kubernetes) that
provisions resources from a claim, synced by Argo CD. crossplane comes off the
Hub until this is claimed; re-add its `appName: crossplane` element to
`appset-infra-helm.yaml` in every env when you start.
