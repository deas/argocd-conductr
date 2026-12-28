#!/usr/bin/env bash
# The session `make record-change-loop` records into assets/change-loop.cast:
# edit, commit, push, the Hub follows, the Baseline still holds. Runs in
# CHANGE_LOOP_CLONE, a throwaway clone (tools/record-change-loop).
set -euo pipefail

# shellcheck source=assets/recording-lib.sh
. "$(dirname "$0")/recording-lib.sh"

rollout=apps/apps/orders/envs/kind/rollout.yml
replicas=5
key_delay=0.1

run() { # <command> - type it, then run it
  type_command "$1" "$key_delay"
  eval "$1"
  echo
  sleep 2
}

orders_state() { # sync status, health, ready pods, as Argo CD and the Rollout report them
  echo "$(hub -n argocd get application orders -o jsonpath='{.status.sync.status} {.status.health.status}')" \
    "$(hub -n orders get rollout simple-rollout -o jsonpath='{.status.readyReplicas}')"
}

watch_orders_follow() {
  local sync health ready
  until [ "$SECONDS" -ge 180 ]; do
    read -r sync health ready <<<"$(orders_state)"
    printf '\r\e[K%ss after the push: orders %s, %s, %s/%s pods ready' \
      "$SECONDS" "$sync" "$health" "$ready" "$replicas"
    if [ "$sync $health $ready" = "Synced Healthy $replicas" ]; then
      echo
      return
    fi
    sleep 0.5
  done
  echo "orders did not follow within 3 minutes" >&2
  return 1
}

synced_commit_is_pushed_one() {
  local synced pushed
  synced=$(hub -n argocd get application orders -o jsonpath='{.status.sync.revision}')
  pushed=$(tools/gitea git ls-remote "$(tools/gitea url)" refs/heads/main | cut -f1)
  [ "$synced" = "$pushed" ] || { echo "orders is at $synced, not at $pushed" >&2; return 1; }
}

cd "$CHANGE_LOOP_CLONE"
git config user.name demo
git config user.email demo@localhost

run "sed -i 's/replicas: 4/replicas: $replicas/' $rollout"
run "git --no-pager diff --color -U1"
run "git commit -am 'feat(orders): $replicas replicas'"
type_command "make gitea-push" "$key_delay"
make gitea-push 2>&1 | only_lines '^(==> |SUCCESS! )'
SECONDS=0
watch_orders_follow
printf '\e[1;32mThe Hub runs the change\e[0m\n\n'
sleep 3
run "make test"
synced_commit_is_pushed_one
sleep 3
