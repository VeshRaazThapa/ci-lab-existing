#!/usr/bin/env bash
# Tests for run_api_tests.sh: which pytest runs each shard starts. A stand-in `uv` records them.
set -euo pipefail
cd "$(dirname "$0")"
status=0
stub=$(mktemp -d)
printf '#!/usr/bin/env bash\necho "$*" >>"%s/calls"\n' "$stub" >"$stub/uv"
chmod +x "$stub/uv"

# check <name> <shard> <suite> <coverage> <expected call>...
check() {
  local name=$1 expected got
  : >"$stub/calls"
  PATH="$stub:$PATH" ./run_api_tests.sh "$2" "$3" "$4" || true
  shift 4
  expected=$(printf '%s\n' "$@")
  got=$(<"$stub/calls")
  if [[ $got != "$expected" ]]; then
    printf 'FAIL: %s: got\n%s\n' "$name" "$got" >&2
    status=1
  fi
}

greedy=tests/test_route_planner_greedy.py order=tests/test_route_planner_order.py
rest="--ignore=$greedy --ignore=$order"
# No selector can tell that this test depends on reports.py: it only compares imported constants.
limits="run pytest tests/test_client_limits.py"

check "related, other tests" rest related false "$limits" "run pytest $rest --testmon"
check "related, a slow file" greedy related false "run pytest $greedy --testmon"
check "full" order full false "run pytest $order --testmon-noselect"
check "full with coverage" rest full true "run pytest $rest --testmon-noselect --cov --cov-report="

((status == 0)) && echo "run_api_tests: all cases pass"
exit $status
