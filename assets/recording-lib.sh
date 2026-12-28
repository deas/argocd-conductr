# shellcheck shell=bash
# Shared by the recorded sessions (assets/*.sh); sourced, not run.

# Called from make, a nested make would print this checkout's path
unset MAKELEVEL MAKEFLAGS MFLAGS

hub() { kubectl --context "$HUB_CONTEXT" "$@"; }

type_command() { # <command> [seconds per key] - type it at a prompt
  local i
  printf '\e[1;32m$\e[0m '
  for ((i = 0; i < ${#1}; i++)); do
    printf '%s' "${1:i:1}"
    sleep "${2:-0.3}"
  done
  sleep "$(jq -n "${2:-0.3} * 10")"
  echo
}

run() { # <command> [seconds per key] - type it, then run it
  type_command "$@"
  eval "$1"
  echo
  sleep 2
}

# Record only the lines that match, without color: the full output of some
# targets holds private keys and paths on this machine.
only_lines() { # <extended regex>
  sed -u 's/\x1b\[[0-9;]*m//g' | grep --line-buffered -E "$1" | fold -s -w 98
}

# The commit the Hub reads
gitea_main() { tools/gitea git ls-remote "$(tools/gitea url)" refs/heads/main | cut -f1; }

elapsed() { printf '%02d:%02d' $((SECONDS / 60)) $((SECONDS % 60)); }
