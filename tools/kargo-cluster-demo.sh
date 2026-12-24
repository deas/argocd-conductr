#!/usr/bin/env bash
# End-to-end demo of the one pipeline (assets/kargo/manifest-kargo.yaml,
# ADR 0002, see docs/kargo-promotion.md):
#
#   1. bump APP_VERSION in apps/apps/orders/base and push it to main on the
#      Hub's git server
#   2. the `cluster` Warehouse turns that commit into Freight (every commit
#      of main qualifies)
#   3. auto-promotion into cluster-test (the Hub, no Gate) verifies it once
#      the Hub's root app synced exactly that commit
#   4. we promote it to cluster-prod - the workload cluster - by creating a
#      Promotion with kubectl. cluster-prod is sharded: the Promotion runs on
#      the Kargo controller ON the workload cluster, moves the Gate
#      stage/cluster-prod to the commit, and that cluster's own Argo CD pulls
#      it (pull model, envs/workload)
#   5. we roll back: promote the Freight cluster-prod had before, which moves
#      the Gate back
#
# Each step shows `git log stage/cluster-prod..main` on the Hub's git
# server: what the workload cluster has not received yet.
#
# Assumes: hub cluster with kargo synced, workload cluster
# provisioned with its own Argo CD (tf/workload.tfvars) and its shard
# controller wired to the hub (tools/kargo-shard-kubeconfig.sh),
# `make kargo-setup` applied, the Hub reachable at HUB_CONTEXT and, on GitHub,
# push rights on the repo.

set -euo pipefail

project=kargo-default
warehouse=cluster
repo_root=$(git rev-parse --show-toplevel)
deployment_yml=apps/apps/orders/base/deployment.yml
workload_context=kind-argocd-conductr-workload
# The Hub's kube context (the Makefile exports it from HUB_CLUSTER), not the
# current one: cluster-workload-up leaves that on the workload cluster.
hub_context=${HUB_CONTEXT:-kind-${HUB_CLUSTER:-argocd-conductr-helm}}
kubectl() { command kubectl --context "$hub_context" "$@"; }
workload_kubectl() { command kubectl --context "$workload_context" "$@"; }

log() { echo "==> $*"; }

# wait_for <description> <attempts> <sleep_s> <command...>
wait_for() {
  local desc=$1 attempts=$2 pause=$3; shift 3
  for _ in $(seq 1 "$attempts"); do
    if "$@" >/dev/null 2>&1; then log "$desc: OK"; return 0; fi
    sleep "$pause"
  done
  echo "Timed out waiting for: $desc" >&2
  return 1
}

# The branch the Warehouse watches (set by make kargo-setup from the checkout):
# the bump commit must land there to become Freight.
watched_branch() {
  kubectl -n "$project" get warehouse "$warehouse" -o jsonpath='{.spec.subscriptions[0].git.branch}'
}

require_on_source_branch() {
  local current
  current=$(git -C "$repo_root" rev-parse --abbrev-ref HEAD)
  [ "$current" = "$source_branch" ] ||
    { echo "Warehouse '$warehouse' watches '$source_branch' but the checkout is on '$current' - switch branch or rerun 'make kargo-setup'" >&2; exit 1; }
}

require() {
  kubectl get ns "$project" >/dev/null 2>&1 ||
    { echo "project namespace '$project' missing - run 'make kargo-setup'" >&2; exit 1; }
  kubectl -n "$project" get warehouse "$warehouse" >/dev/null 2>&1 ||
    { echo "warehouse '$warehouse' missing - run 'make kargo-setup'" >&2; exit 1; }
  workload_kubectl get nodes >/dev/null 2>&1 ||
    { echo "cannot reach workload cluster context $workload_context" >&2; exit 1; }
  workload_kubectl -n argocd get app orders >/dev/null 2>&1 ||
    { echo "workload-cluster apps missing - is its Argo CD up (tf/workload.tfvars, envs/workload)?" >&2; exit 1; }
  workload_kubectl -n kargo get deploy kargo-controller >/dev/null 2>&1 ||
    { echo "workload shard controller missing - run tools/kargo-shard-kubeconfig.sh and check envs/workload/app-kargo-shard.yaml" >&2; exit 1; }
}

# The hub's git server: its in-cluster Gitea (the default) or GitHub
push_source() {
  if "$repo_root/tools/gitea" active; then
    make -s -C "$repo_root" gitea-push
  else
    git push --quiet origin "$source_branch"
  fi
}

# git against the Hub's git server, reaching Gitea through a port-forward
server_git() {
  if "$repo_root/tools/gitea" active; then "$repo_root/tools/gitea" git "$@"; else git "$@"; fi
}

# The commit main names on the Hub's git server: on Gitea it is the commit
# pushed plus gitops-push's URL rewrite, and that is what becomes Freight
server_main() {
  server_git ls-remote "$server" refs/heads/main | cut -f1
}

show_gate_lag() {
  server_git -C "$server_mirror" fetch -q "$server" '+refs/heads/main:refs/heads/main' "+refs/heads/$gate:refs/heads/$gate"
  log "git log $gate..main (what the workload cluster has not received):"
  git -C "$server_mirror" log --oneline "$gate..main" | sed 's/^/    /'
  git -C "$server_mirror" diff --quiet "$gate" main && echo "    (none: the Gate is main)" || true
}

# The Freight a Stage runs now, if any
current_freight() { # <stage>
  kubectl -n "$project" get stage "$1" -o json |
    jq -r --arg origin "Warehouse/$warehouse" '.status.freightHistory[0].items[$origin].name // empty'
}

bump_version() {
  cd "$repo_root"
  local current next
  current=$(sed -n '/name: APP_VERSION/{n;s/.*value: "\(.*\)"/\1/p}' "$deployment_yml")
  next=$((current + 1))
  sed -i "/name: APP_VERSION/{n;s/value: \"$current\"/value: \"$next\"/}" "$deployment_yml"
  git add "$deployment_yml"
  git commit --quiet -m "chore(orders): bump APP_VERSION to $next for kargo cluster demo"
  push_source
  commit=$(server_main)
  log "Pushed APP_VERSION=$next, main on the Hub's git server is $commit"
}

# Freight of this script's Warehouse only, should the project hold others
freight_for_commit() { # <commit>
  kubectl -n "$project" get freight \
    -o jsonpath='{range .items[?(@.origin.name=="'"$warehouse"'")]}{.metadata.name}={.commits[0].id} {end}' 2>/dev/null |
    tr ' ' '\n' | sed -n "s/=$1\$//p" | grep .
}

promotion_phase() { # <stage> <freight>
  kubectl -n "$project" get promotions \
    -o jsonpath='{range .items[?(@.spec.freight=="'"$2"'")]}{.spec.stage}={.status.phase} {end}' 2>/dev/null |
    tr ' ' '\n' | grep -x "$1=Succeeded"
}

freight_verified_in() { # <freight> <stage>
  kubectl -n "$project" get freight "$1" \
    -o jsonpath='{.status.verifiedIn}' 2>/dev/null | grep "\"$2\""
}

workload_orders_version() {
  workload_kubectl -n orders get deploy simple-deployment \
    -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="APP_VERSION")].value}' 2>/dev/null
}

workload_runs_version() { # <expected>
  [ "$(workload_orders_version)" = "$1" ]
}

# Time-sortable ULID (Crockford base32, lowercase) - the stage controller
# assumes Promotion names sort chronologically and silently ignores ones that
# sort before status.lastPromotion (regular_stages.go), so kubectl-created
# Promotions must mimic kargo's <stage>.<ulid>.<freight-prefix> naming
ulid() {
  local a=0123456789abcdefghjkmnpqrstvwxyz ms=$(( $(date +%s%N) / 1000000 )) out="" i c
  for i in 9 8 7 6 5 4 3 2 1 0; do c=$(( (ms >> (5 * i)) & 31 )); out="$out${a:$c:1}"; done
  for i in $(seq 1 16); do out="$out${a:$((RANDOM % 32)):1}"; done
  echo "$out"
}

promotion_succeeded() { # <promotion>
  [ "$(kubectl -n "$project" get promotion "$1" -o jsonpath='{.status.phase}' 2>/dev/null)" = Succeeded ]
}

# Prints the name of the Promotion created: Kargo's webhook may name it
# anew, so wait on that one
promote() { # <stage> <freight> <task>
  # Directly-created Promotions must carry their steps - the admission
  # webhook only inflates task refs, it does not copy the Stage's
  # promotionTemplate
  kubectl create -o jsonpath='{.metadata.name}' -f - <<EOF
apiVersion: kargo.akuity.io/v1alpha1
kind: Promotion
metadata:
  name: $1.$(ulid).${2:0:7}
  namespace: $project
spec:
  stage: $1
  freight: $2
  steps:
    - task:
        name: $3
      as: promote
EOF
}

promote_to_prod() { # <freight> <expected APP_VERSION>
  local name
  name=$(promote cluster-prod "$1" promote-gate)
  log "Promotion $name created"
  wait_for "Promotion $name Succeeded" 60 10 promotion_succeeded "$name"
  wait_for "workload-cluster orders runs APP_VERSION=$2" 30 10 workload_runs_version "$2"
}

require
source_branch=$(watched_branch)
require_on_source_branch
gate=stage/cluster-prod
server=$(kubectl -n argocd get application root -o jsonpath='{.spec.source.repoURL}')
server_mirror=$(mktemp -d)
trap 'rm -rf "$server_mirror"' EXIT
git init -q --bare "$server_mirror"
previous_freight=$(current_freight cluster-prod)
previous_version=$(workload_orders_version)
show_gate_lag
bump_version

log "Refreshing Warehouse (default poll interval is several minutes)"
kubectl -n "$project" annotate warehouse "$warehouse" \
  kargo.akuity.io/refresh="$(date +%s)" --overwrite >/dev/null

log "Waiting for Freight from $commit"
wait_for "Freight discovered" 30 10 freight_for_commit "$commit"
freight=$(freight_for_commit "$commit")
log "Freight: $freight"

next=$(sed -n '/name: APP_VERSION/{n;s/.*value: "\(.*\)"/\1/p}' "$deployment_yml")

log "Waiting for auto-promotion into cluster-test (hub)"
wait_for "Promotion cluster-test/$freight Succeeded" 60 10 promotion_phase cluster-test "$freight"

log "Waiting for Freight verification in cluster-test (the Hub's root app synced it)"
wait_for "Freight verified in cluster-test" 30 10 freight_verified_in "$freight" cluster-test

show_gate_lag

log "Promoting to cluster-prod (the manual decision - a human creating a Promotion)"
promote_to_prod "$freight" "$next"
show_gate_lag

if [ -z "$previous_freight" ]; then
  log "cluster-prod had no Freight before: nothing to roll back to"
else
  log "Rolling back cluster-prod to the Freight before ($previous_freight)"
  promote_to_prod "$previous_freight" "$previous_version"
  show_gate_lag
fi

log "Done: APP_VERSION=$next went $source_branch -> cluster-test (hub) -> cluster-prod (workload cluster)${previous_freight:+, and back to APP_VERSION=$previous_version}"
kubectl -n "$project" get stages
