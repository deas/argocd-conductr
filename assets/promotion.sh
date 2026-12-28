#!/usr/bin/env bash
# The session `make record-promotion` records into assets/promotion.cast:
# `make kargo-cluster-demo`, a version bump promoted from the Hub to the
# Workload Cluster and rolled back. Runs in SESSION_CLONE, a throwaway clone
# (tools/record-from-clone), so the bump never reaches the checkout.
set -euo pipefail

# shellcheck source=assets/recording-lib.sh
. "$(dirname "$0")/recording-lib.sh"

# The demo's own log, the commits the Gate lacks, and why it refuses to start
demo_progress='^(==> |    ([0-9a-f]{7,} |\(none)|.* missing |cannot reach |Timed out )'

require_rollback_target() {
  [ -n "$(hub -n kargo-default get stage cluster-prod -o jsonpath='{.status.freightHistory[0].id}')" ] ||
    { echo "cluster-prod never got a Freight, so there is nothing to roll back to: run 'make kargo-cluster-demo' once" >&2; exit 1; }
}

cd "$SESSION_CLONE"
require_rollback_target
type_command "make kargo-cluster-demo"
make kargo-cluster-demo 2>&1 | only_lines "$demo_progress"
printf '\n\e[1;32m%s  promoted and rolled back, by moving one branch\e[0m\n' "$(elapsed)"
sleep 10
