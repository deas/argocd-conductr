#!/usr/bin/env bash
# The session `make record-bring-up` records into assets/bring-up.cast: a cold
# Hub bring-up, its Argo CD apps settling, and the Baseline check. It types
# slowly on purpose: the GIF plays several times faster than real time.
set -euo pipefail

hub() { kubectl --context "$HUB_CONTEXT" -n argocd "$@"; }

type_command() { # <command> - type it at a prompt
  local i
  printf '\e[1;32m$\e[0m '
  for ((i = 0; i < ${#1}; i++)); do
    printf '%s' "${1:i:1}"
    sleep 0.3
  done
  sleep 3
  echo
}

# Only these lines of `make cluster-up` are recorded: its full output prints
# the cluster's kubeconfig, private key included, and paths on this machine.
progress_lines() {
  sed -u 's/\x1b\[[0-9;]*m//g' |
    grep --line-buffered -E \
      -e '^(kind_cluster|helm_release|module\.argocd_helm\[0\]\.helm_release)[^ ]*: (Creating\.\.\.|Still creating|Creation complete)' \
      -e '^(Apply complete!|Argo CD: http://localhost:|cloud-provider-kind: |==> |SUCCESS! )' |
    cut -c1-98
}

# One line per app: name, sync status, health
apps() {
  hub get applications -o json |
    jq -r '.items[] | [.metadata.name, .status.sync.status // "Unknown", .status.health.status // "Missing"] | @tsv'
}

settled_count() { grep -c $'\tSynced\tHealthy$' <<<"$1" || true; }

elapsed() { printf '%02d:%02d' $((SECONDS / 60)) $((SECONDS % 60)); }

show_apps() { # <apps> - redraw the screen: the clock and count, then the apps
  local green=$'\e[32m' yellow=$'\e[33m' reset=$'\e[0m'
  printf '\e[H\e[2J\e[1m%s  %s/%s apps Synced and Healthy\e[0m\n\n' \
    "$(elapsed)" "$(settled_count "$1")" "$(wc -l <<<"$1")"
  awk -F'\t' -v green="$green" -v yellow="$yellow" -v reset="$reset" '
    { color = ($2 == "Synced" && $3 == "Healthy") ? green : yellow
      printf "%s%-34s %-10s %s%s\n", color, $1, $2, $3, reset }' <<<"$1"
}

watch_apps_settle() {
  local current
  until [ "$SECONDS" -ge 1500 ]; do
    current=$(apps)
    show_apps "$current"
    [ "$(settled_count "$current")" -lt "$(wc -l <<<"$current")" ] || return 0
    sleep 2
  done
  echo "the apps did not settle within 25 minutes" >&2
  return 1
}

# Called from make, a nested make would print this checkout's path
unset MAKELEVEL MAKEFLAGS MFLAGS

type_command "make cluster-up"
make cluster-up 2>&1 | progress_lines
sleep 5
watch_apps_settle
sleep 10
echo
type_command "make test"
make test
printf '\n\e[1;32m%s  the Hub meets its Baseline\e[0m\n' "$(elapsed)"
sleep 5
