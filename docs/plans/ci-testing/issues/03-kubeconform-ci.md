# 03 — kubeconform in CI

Status: done
Blocked by: none

`kubeconform` in CI.

## Comments

2026-12-20 — Done: `tools/validate.sh [env]` renders what each env's ApplicationSets
deploy (helm per element with the shared + class values, kustomize per misc
overlay, the argo-cd app) and kubeconforms it against the core and
datreeio CRD-catalog schemas. The `test` workflow runs it for kind-helm,
kind-olm and vind-helm. The old script was an unadapted Flux copy that
validated a non-existent `./clusters` and yq-parsed raw helm templates.
