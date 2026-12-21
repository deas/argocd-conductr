#!/usr/bin/env bash
#
# Render what an env's Argo CD apps deploy - the way their ApplicationSets
# render it - and validate the result with kubeconform.
#
# Usage: tools/validate.sh [env]   (default: kind-helm, the hub)
#
# Needs helm, kustomize, yq, jq and kubeconform (pinned in .tool-versions)
# and network access for the remote charts and CRD schemas.

set -o errexit -o nounset -o pipefail

readonly ENV_NAME=${1:-kind-helm}
readonly ENV_DIR="envs/${ENV_NAME}"
readonly CLASS=kind
readonly KUBE_VERSION=1.36.4
# Capabilities a live hub has, so charts render their monitoring objects.
readonly API_VERSIONS=(
  monitoring.coreos.com/v1
  monitoring.coreos.com/v1/ServiceMonitor
  monitoring.coreos.com/v1/PodMonitor
  monitoring.coreos.com/v1/PrometheusRule
)
readonly CRD_CATALOG='https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json'

out_dir=$(mktemp -d)
src_dir=$(mktemp -d) # git-hosted charts, kept out of what is validated
trap 'rm -rf "$out_dir" "$src_dir"' EXIT

log() { echo "INFO - $*" >&2; }

elements() { # appset file -> one JSON object per list element
  yq -o=json '.spec.generators[0].matrix.generators[0].list.elements' "$1" | jq -c '.[]'
}

field() { jq -r ".$2 // empty" <<<"$1"; }

helm_template() { # release, chart args... (values and chart source)
  local release=$1
  shift
  helm template "$release" "$@" --include-crds --kube-version "$KUBE_VERSION" \
    "${API_VERSIONS[@]/#/--api-versions=}"
}

values_args() { # component dir -> -f flags for the shared + class values
  local dir=$1
  for values in "$dir/values.yaml" "$dir/envs/$CLASS/values.yaml"; do
    [[ -f $values ]] && printf -- '-f\n%s\n' "$values"
  done
}

git_chart() { # repo, revision, chart path -> the chart's local checkout
  local dir
  dir="$src_dir/$(basename "$1" .git)"
  [[ -d $dir ]] || git clone --quiet --depth 1 --branch "$2" "$1" "$dir"
  echo "$dir/$3"
}

chart_source() { # remote element -> chart reference flags
  local repo=$1 name=$2
  if [[ $repo == *.git ]]; then
    git_chart "$repo" "$(field "$3" targetRevision)" "$(field "$3" chartPath)"
  elif [[ $repo == http* ]]; then
    printf -- '%s\n--repo\n%s\n' "$name" "$repo"
  else
    printf -- 'oci://%s/%s\n' "$repo" "$name"
  fi
}

render_remote_chart() { # infra-helm element
  local name chart repo version
  name=$(field "$1" appName)
  chart=$(field "$1" chart)
  repo=$(field "$1" repoURL)
  version=$(field "$1" targetRevision)
  log "Rendering remote chart $name $version"
  mapfile -t source < <(chart_source "$repo" "${chart:-$name}" "$1")
  mapfile -t values < <(values_args "apps/infra/$name")
  helm_template "$name" "${source[@]}" --version "$version" "${values[@]}" \
    -n "$(field "$1" namespace)" >"$out_dir/$name.yaml"
}

render_local_chart() { # infra-helm-local element
  local name path
  name=$(field "$1" appName)
  path=$(field "$1" chartPath)
  log "Rendering local chart $path"
  mapfile -t values < <(values_args "$path")
  helm_template "$name" "$path" "${values[@]}" -n "$(field "$1" namespace)" \
    >"$out_dir/$name.yaml"
}

render_kustomization() { # infra-misc element
  local name
  name=$(field "$1" appName)
  log "Building kustomization apps/infra/$name/envs/$CLASS"
  kustomize build --enable-helm --load-restrictor=LoadRestrictionsNone \
    "apps/infra/$name/envs/$CLASS" >"$out_dir/$name.yaml"
}

argo_cd_values_args() { # app file -> -f flags from its $values valueFiles
  yq '.spec.sources[0].helm.valueFiles[]' "$1" | sed 's#^[$]values/##' |
    while IFS= read -r values; do printf -- '-f\n%s\n' "$values"; done
}

render_argo_cd_chart() {
  local app=$1 version
  version=$(yq '.spec.sources[0].targetRevision' "$app")
  log "Rendering argo-cd chart $version"
  mapfile -t values < <(argo_cd_values_args "$app")
  helm_template argo-cd argo-cd --repo "$(yq '.spec.sources[0].repoURL' "$app")" \
    --version "$version" "${values[@]}" -n argocd >"$out_dir/argo-cd.yaml"
}

render_argo_cd() { # the control plane's own argo-cd Application
  local app="$ENV_DIR/app-argo-cd.yaml" path
  path=$(yq '.spec.source.path // ""' "$app")
  if [[ -n $path ]]; then
    log "Building kustomization $path"
    kustomize build --enable-helm "$path" >"$out_dir/argo-cd.yaml"
  else
    render_argo_cd_chart "$app"
  fi
}

render_each() { # appset file, render function
  local element
  [[ -f $1 ]] || return 0
  while IFS= read -r element; do
    "$2" "$element"
  done < <(elements "$1")
}

validate_rendered() {
  log "Validating $ENV_DIR and the rendered apps"
  kubeconform -strict -summary -ignore-missing-schemas \
    -kubernetes-version "$KUBE_VERSION" \
    -schema-location default -schema-location "$CRD_CATALOG" \
    "$ENV_DIR" "$out_dir"
}

render_each "$ENV_DIR/appset-infra-helm.yaml" render_remote_chart
render_each "$ENV_DIR/appset-infra-helm-local.yaml" render_local_chart
render_each "$ENV_DIR/appset-infra-misc.yaml" render_kustomization
render_argo_cd
validate_rendered
