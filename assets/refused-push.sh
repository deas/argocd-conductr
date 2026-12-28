#!/usr/bin/env bash
# The session `make record-refused-push` records into assets/refused-push.cast:
# a commit kustomize accepts but the API server would not, stopped by the Sync
# Rehearsal before it leaves the checkout. Runs in SESSION_CLONE, a throwaway
# clone (tools/record-from-clone).
set -euo pipefail

# shellcheck source=assets/recording-lib.sh
. "$(dirname "$0")/recording-lib.sh"

orders=apps/apps/orders/envs/kind
key_delay=0.08

push_is_refused() {
  ! make gitea-push 2>&1 | only_lines '^(==> |!!! |  app )'
}

cd "$SESSION_CLONE"
main_before=$(gitea_main)

run "sed -i 's/replicas: 4/replicas: \"5\"/' $orders/rollout.yml" "$key_delay"
run "kubectl kustomize $orders > /dev/null && echo 'kustomize: fine'" "$key_delay"
run "git commit -am 'feat(orders): 5 replicas'" "$key_delay"
type_command "make gitea-push" "$key_delay"
push_is_refused || { echo "the push was not refused" >&2; exit 1; }
[ "$(gitea_main)" = "$main_before" ] || { echo "the Hub's Gitea moved" >&2; exit 1; }
printf '\n\e[1;32mThe Hub still runs %s: nothing reached it\e[0m\n' "${main_before:0:7}"
sleep 5
