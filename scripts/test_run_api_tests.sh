#!/usr/bin/env bash
# Tests for run_api_tests.sh: which pytest runs each shard starts. A stand-in `uv` records them.
set -euo pipefail
cd "$(dirname "$0")"
status=0
export FAILS=
stub=$(mktemp -d)
printf '#!/usr/bin/env bash\necho "$*" >>"%s/calls"\n[[ -z $FAILS || $* != *"$FAILS"* ]]\n' "$stub" >"$stub/uv"
chmod +x "$stub/uv"

# check <name> <shard> <suite> <coverage> <expected call>...
# With FAILS set, the stand-in fails any call holding that text, and the script must fail too.
check() {
  local name=$1 expected got code=0
  : >"$stub/calls"
  PATH="$stub:$PATH" ./run_api_tests.sh "$2" "$3" "$4" || code=$?
  shift 4
  if ((!code != !${#FAILS})); then
    echo "FAIL: $name: exit $code" >&2
    status=1
  fi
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
FAILS=test_client_limits check "limits fail, the rest still runs" rest related false "$limits" "run pytest $rest --testmon"
FAILS=--testmon check "related tests fail" rest related false "$limits" "run pytest $rest --testmon"

((status == 0)) && echo "run_api_tests: all cases pass"
exit $status
