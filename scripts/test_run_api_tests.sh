#!/usr/bin/env bash
# Tests for run_api_tests.sh: which pytest run each shard starts. A stand-in `uv` lists the tests
# in $IDS when asked to collect, and records every other call.
set -euo pipefail
cd "$(dirname "$0")"
status=0
export FAILS= IDS
stub=$(mktemp -d)
export CALLS=$stub/calls
cat >"$stub/uv" <<'STUB'
#!/usr/bin/env bash
if [[ " $* " == *" --collect-only "* ]]; then
  for id in $IDS; do
    for arg in "$@"; do
      # pytest deselects by prefix.
      [[ $arg == --deselect=* && $id == "${arg#--deselect=}"* ]] && continue 2
    done
    echo "$id"
  done
  exit 0
fi
echo "$*" >>"$CALLS"
[[ -z $FAILS || $* != *"$FAILS"* ]]
STUB
chmod +x "$stub/uv"

a=tests/t.py::a
four="$a[0] $a[1] $a[2] $a[3]"
IDS=$four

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
first="--deselect=$a[1] --deselect=$a[3]" second="--deselect=$a[0] --deselect=$a[2]"
related="--testmon --testmon-forceselect"
# No selector can tell that this test depends on reports.py: it only compares imported constants.
limits="run pytest tests/test_client_limits.py"

check "first half" greedy-1 related false "run pytest $greedy $first $related"
check "second half" greedy-2 related false "run pytest $greedy $second $related"
check "full" order-1 full false "run pytest $order $first --testmon-noselect"
check "full with coverage" rest-2 full true "run pytest $rest $second --testmon-noselect --cov --cov-report="
check "limits run in one shard" rest-1 related false "$limits" "run pytest $rest $first $related"
check "no limits in the other" rest-2 related false "run pytest $rest $second $related"
FAILS=test_client_limits check "limits fail, the rest still runs" rest-1 related false \
  "$limits" "run pytest $rest $first $related"
FAILS=--testmon check "related tests fail" rest-1 related false "$limits" "run pytest $rest $first $related"

IDS="$four $a[4]" check "a new seed lands in one half" greedy-1 full false \
  "run pytest $greedy $first --testmon-noselect"
# Deselecting "b" would also deselect "b_long", which this half must run.
IDS="tests/t.py::b tests/t.py::b_long" check "a test that would be lost" greedy-2 full false
check "a shard that does not exist" greedy-3 full false

# A shard missing from the workflow would drop its tests without a failure.
matrix=$(grep -E '^ +shard: \[' ../.github/workflows/api-tests.yml | sed 's/^ *//')
if [[ $matrix != "shard: [greedy-1, greedy-2, order-1, order-2, rest-1, rest-2]" ]]; then
  echo "FAIL: the workflow must run both halves of every group: $matrix" >&2
  status=1
fi

((status == 0)) && echo "run_api_tests: all cases pass"
exit $status
