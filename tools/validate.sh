#!/usr/bin/env bash
#
# Render what an env's Argo CD apps deploy - the way Argo CD would render
# them, from the working tree - and validate the result with kubeconform.
#
# Usage: tools/validate.sh [env [render-dir]]   (default env: kind-helm, the hub)
#
# Without a render-dir the renders go to a temp directory, removed on exit.
# With one (it must be missing or empty) they stay there, one directory per
# Argo CD app:
#
#   <render-dir>/<app>/manifests.yaml   everything the app deploys
#   <render-dir>/<app>/app.json         {"name", "namespace", "syncOptions"}
#
# "namespace" is the app's destination namespace ("" when it has none) and
# "syncOptions" its syncPolicy.syncOptions, as Argo CD reads them (for
# example "CreateNamespace=true", "ServerSideApply=true"). The apps are the
# env's root, its argo-cd and other plain Applications, one per element of
# its infra ApplicationSets, and one per Rendered Config (<app>-<stage>,
# from apps/apps/<app>/stages/<stage>). Sources that track another branch
# are rendered from the working tree all the same.
#
# KUBECONFORM=skip only renders (the Sync Rehearsal, test/rehearsal_test.go,
# checks the render itself).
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

[[ -d $ENV_DIR ]] || {
  echo "ERROR - no env $ENV_DIR" >&2
  exit 1
}

src_dir=$(mktemp -d) # git-hosted charts and inline values, kept out of the renders
if [[ -n ${2:-} ]]; then
  render_dir=$2
  if [[ -n $(ls -A "$render_dir" 2>/dev/null) ]]; then
    echo "ERROR - render dir $render_dir is not empty" >&2
    exit 1
  fi
  mkdir -p "$render_dir"
  trap 'rm -rf "$src_dir"' EXIT
else
  render_dir=$(mktemp -d)
  trap 'rm -rf "$render_dir" "$src_dir"' EXIT
fi

log() { echo "INFO - $*" >&2; }

elements() { # appset file -> one JSON object per list element
  yq -o=json '.spec.generators[0].matrix.generators[0].list.elements' "$1" | jq -c '.[]'
}

field() { jq -r ".$2 // empty" <<<"$1"; }

sync_options() { # manifest file, spec path -> its syncOptions as JSON
  yq -o=json -I=0 "$2.syncPolicy.syncOptions // []" "$1"
}

manifests_of() { # app name -> where its render goes
  mkdir -p "$render_dir/$1"
  echo "$render_dir/$1/manifests.yaml"
}

describe_app() { # app name, destination namespace, syncOptions JSON
  jq -n --arg name "$1" --arg namespace "$2" --argjson syncOptions "$3" \
    '{name: $name, namespace: $namespace, syncOptions: $syncOptions}' \
    >"$render_dir/$1/app.json"
}

destination_namespace() { # appset file, element -> the element's namespace
  local namespace
  namespace=$(yq '.spec.template.spec.destination.namespace // ""' "$1")
  namespace=${namespace//'{{ .namespace }}'/$(field "$2" namespace)}
  if [[ $namespace == *'{{'* ]]; then
    echo "ERROR - $1: unsupported destination namespace $namespace" >&2
    return 1
  fi
  echo "$namespace"
}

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

chart_source() { # repo, chart name, element -> chart reference flags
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
    -n "$(field "$1" namespace)"
}

render_local_chart() { # infra-helm-local element
  local name path
  name=$(field "$1" appName)
  path=$(field "$1" chartPath)
  log "Rendering local chart $path"
  mapfile -t values < <(values_args "$path")
  helm_template "$name" "$path" "${values[@]}" -n "$(field "$1" namespace)"
}

build_kustomization() { # kustomization dir
  log "Building kustomization $1"
  kustomize build --enable-helm --load-restrictor=LoadRestrictionsNone "$1"
}

render_kustomization() { # infra-misc element
  build_kustomization "apps/infra/$(field "$1" appName)/envs/$CLASS"
}

render_each() { # appset file, render function
  local element name
  [[ -f $1 ]] || return 0
  while IFS= read -r element; do
    name=$(field "$element" appName)
    "$2" "$element" >"$(manifests_of "$name")"
    describe_app "$name" "$(destination_namespace "$1" "$element")" \
      "$(sync_options "$1" .spec.template.spec)"
  done < <(elements "$1")
}

render_directory() { # dir -> its manifests, the way a directory source reads them
  local file
  log "Reading directory $1"
  for file in "$1"/*.yaml "$1"/*.yml; do
    [[ -f $file ]] && printf -- '---\n' && cat "$file"
  done
  return 0
}

render_path() { # source path in the working tree
  if [[ -f $1/kustomization.yaml || -f $1/kustomization.yml ]]; then
    build_kustomization "$1"
  else
    render_directory "$1"
  fi
}

app_source() { # Application file -> its first source as JSON
  yq -o=json '.spec.sources[0] // .spec.source' "$1"
}

app_values_args() { # Application file, source JSON -> -f flags for its values
  local inline
  jq -r '.helm.valueFiles // [] | .[]' <<<"$2" | sed 's#^[$]values/##' |
    while IFS= read -r values; do printf -- '-f\n%s\n' "$values"; done
  if jq -e '.helm.valuesObject' <<<"$2" >/dev/null; then
    inline="$src_dir/$(yq '.metadata.name' "$1")-values.json"
    jq '.helm.valuesObject' <<<"$2" >"$inline"
    printf -- '-f\n%s\n' "$inline"
  fi
}

render_app_chart() { # Application file, source JSON
  local name version release
  local -a source values
  name=$(field "$2" chart)
  version=$(field "$2" targetRevision)
  release=$(jq -r '.helm.releaseName // empty' <<<"$2")
  log "Rendering chart $name $version"
  mapfile -t source < <(chart_source "$(field "$2" repoURL)" "$name" "$2")
  mapfile -t values < <(app_values_args "$1" "$2")
  helm_template "${release:-$(yq '.metadata.name' "$1")}" "${source[@]}" \
    --version "$version" "${values[@]}" -n "$(yq '.spec.destination.namespace' "$1")"
}

render_application() { # plain Application file
  local name source
  name=$(yq '.metadata.name' "$1")
  source=$(app_source "$1")
  if [[ -n $(field "$source" chart) ]]; then
    render_app_chart "$1" "$source" >"$(manifests_of "$name")"
  else
    render_path "$(field "$source" path)" >"$(manifests_of "$name")"
  fi
  describe_app "$name" "$(yq '.spec.destination.namespace // ""' "$1")" \
    "$(sync_options "$1" .spec)"
}

render_applications() { # every plain Application in the env, but the root
  local app
  for app in "$ENV_DIR"/app-*.yaml; do
    [[ $(basename "$app") == app-root.yaml ]] || render_application "$app"
  done
}

render_root() { # the root app: a directory source over the env
  local root="$ENV_DIR/app-root.yaml"
  [[ -f $root ]] || root=envs/app-root.tmpl.yaml
  render_directory "$ENV_DIR" >"$(manifests_of root)"
  describe_app root argocd "$(sync_options "$root" .spec)"
}

render_stages() { # rendered-apps appset -> one app per Rendered Config
  local appset="$ENV_DIR/appset-rendered-apps.yaml" element app stage namespace sync
  [[ -f $appset ]] || return 0
  namespace=$(yq '.spec.template.spec.destination.namespace // ""' "$appset")
  sync=$(sync_options "$appset" .spec.template.spec)
  while IFS= read -r element; do
    app=$(field "$element" appName)
    for stage in "apps/apps/$app/stages"/*/; do
      stage=$(basename "$stage")
      build_kustomization "apps/apps/$app/stages/$stage" >"$(manifests_of "$app-$stage")"
      describe_app "$app-$stage" "$namespace" "$sync"
    done
  done < <(elements "$appset")
}

validate_rendered() {
  log "Validating every app $ENV_DIR deploys"
  find "$render_dir" -name manifests.yaml -print0 |
    xargs -0 kubeconform -strict -summary -ignore-missing-schemas \
      -kubernetes-version "$KUBE_VERSION" \
      -schema-location default -schema-location "$CRD_CATALOG"
}

render_root
render_applications
render_each "$ENV_DIR/appset-infra-helm.yaml" render_remote_chart
render_each "$ENV_DIR/appset-infra-helm-local.yaml" render_local_chart
render_each "$ENV_DIR/appset-infra-misc.yaml" render_kustomization
render_stages
[[ ${KUBECONFORM:-} == skip ]] || validate_rendered
