#!/usr/bin/env bash
# Tests for run_api_tests.sh: which pytest run each shard starts. A stand-in `uv` lists the tests
# in $IDS when asked to collect, and records every other call.
set -euo pipefail
cd "$(dirname "$0")"
status=0
export FAILS=
stub=$(mktemp -d)
export CALLS=$stub/calls
# TEST_HALF is what tests/conftest.py reads.
cat >"$stub/uv" <<'STUB'
#!/usr/bin/env bash
echo "${TEST_HALF:+half $TEST_HALF: }$*" >>"$CALLS"
[[ -z $FAILS || $* != *"$FAILS"* ]]
STUB
chmod +x "$stub/uv"

# check <name> <shard> <suite> <coverage> <expected call>...
# With FAILS set, the stand-in fails any call holding that text. The script must fail when FAILS is
# set or no call is expected.
check() {
  local name=$1 expected got code=0 fail=false
  : >"$CALLS"
  PATH="$stub:$PATH" ./run_api_tests.sh "$2" "$3" "$4" 2>/dev/null || code=$?
  shift 4
  [[ -z $FAILS && $# -gt 0 ]] || fail=true
  if { [[ $fail == true ]] && ((code == 0)); } || { [[ $fail == false ]] && ((code != 0)); }; then
    echo "FAIL: $name: exit $code" >&2
    status=1
  fi
  expected=$( (($# == 0)) || printf '%s\n' "$@")
  got=$(<"$CALLS")
  if [[ $got != "$expected" ]]; then
    printf 'FAIL: %s: got\n%s\n' "$name" "$got" >&2
    status=1
  fi
}

greedy=tests/test_route_planner_greedy.py order=tests/test_route_planner_order.py
rest="--ignore=$greedy --ignore=$order"
# No selector can tell that this test depends on reports.py: it only compares imported constants.
limits_file=tests/test_client_limits.py
limits="run pytest $limits_file"

check "first half" greedy-1 related false "half 1: run pytest $greedy --testmon"
check "second half" greedy-2 related false "half 2: run pytest $greedy --testmon"
check "full" order-1 full false "half 1: run pytest $order --testmon-noselect"
check "full with coverage" rest-2 full true "half 2: run pytest $rest --testmon-noselect --cov --cov-report="
check "limits run in one shard" rest-1 related false "$limits" "half 1: run pytest $rest --testmon"
check "no limits in the other" rest-2 related false "half 2: run pytest $rest --testmon"
FAILS=test_client_limits check "limits fail, the rest still runs" rest-1 related false \
  "$limits" "half 1: run pytest $rest --testmon"
FAILS=--testmon check "related tests fail" rest-1 related false "$limits" "half 1: run pytest $rest --testmon"
check "a shard that does not exist" greedy-3 full false

# A renamed file would fail only the related runs that follow, so fail the change that renames it.
if [[ ! -f ../apps/api/$limits_file ]]; then
  echo "FAIL: run_api_tests.sh runs $limits_file, which does not exist" >&2
  status=1
fi

# A shard missing from the workflow would drop its tests without a failure.
matrix=$(grep -E '^ +shard: \[' ../.github/workflows/api-tests.yml | sed 's/^ *//')
if [[ $matrix != "shard: [greedy-1, greedy-2, order-1, order-2, rest-1, rest-2]" ]]; then
  echo "FAIL: the workflow must run both halves of every group: $matrix" >&2
  status=1
fi

((status == 0)) && echo "run_api_tests: all cases pass"
exit $status
