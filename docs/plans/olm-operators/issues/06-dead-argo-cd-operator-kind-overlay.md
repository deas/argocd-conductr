# 06 — The argo-cd-operator `kind` overlay names a file that does not exist

Status: done
Blocked by: none

**What to build:** `apps/infra/argo-cd-operator` has no overlay that fails to
build.

Its `envs/kind` kustomization lists `klusterlet-klusterlet.yaml` (an OCM
leftover), which is not in the repo, so `kustomize build` of that overlay
fails. Nothing reads the overlay: tofu installs the operator from `base/`
only (`tf/main.tf`, module `argocd_olm`), and no ApplicationSet points at
the component.

- [x] The overlay is deleted, or builds; nothing else referenced it.
- [x] `tools/validate.sh kind-olm` passes.

## Comments

2026-12-20 — Done: deleted `envs/`, the overlay's only folder. No file,
ApplicationSet or tofu module referenced it; the ApplicationSets list their
components by name and `argo-cd-operator` is not one. `base/` still builds,
and `tools/validate.sh` passes for kind-olm and kind-helm. Nothing deployed
changes, so no live check was needed.
