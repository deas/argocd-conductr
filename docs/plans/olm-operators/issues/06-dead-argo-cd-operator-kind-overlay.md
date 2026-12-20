# 06 — The argo-cd-operator `kind` overlay names a file that does not exist

Status: ready-for-agent
Blocked by: none

**What to build:** `apps/infra/argo-cd-operator` has no overlay that fails to
build.

Its `envs/kind` kustomization lists `klusterlet-klusterlet.yaml` (an OCM
leftover), which is not in the repo, so `kustomize build` of that overlay
fails. Nothing reads the overlay: tofu installs the operator from `base/`
only (`tf/main.tf`, module `argocd_olm`), and no ApplicationSet points at
the component.

- [ ] The overlay is deleted, or builds; nothing else referenced it.
- [ ] `tools/validate.sh kind-olm` passes.
