#!/usr/bin/env bash
# Runs one shard of the API tests. Usage: run_api_tests.sh <group>-<half> related|full true|false
# Groups are greedy, order and rest; halves are 1 and 2. The last argument asks for coverage data.
set -euo pipefail
cd "$(dirname "$0")/../apps/api"
shard=$1 suite=$2 coverage=$3 group=${1%-*} half=${1##*-}

greedy=tests/test_route_planner_greedy.py order=tests/test_route_planner_order.py
# Each slow route-planner file is its own group or, for the scale file, in "rest", which takes
# every other file, new ones too.
case $group in
  greedy) files=("$greedy") ;;
  order) files=("$order") ;;
  rest) files=("--ignore=$greedy" "--ignore=$order") ;;
  *) echo "unknown shard: $shard" >&2; exit 2 ;;
esac
[[ $half == [12] ]] || { echo "unknown shard: $shard" >&2; exit 2; }

# A half takes every other test in collection order, so the seeds alternate and a new one is
# picked up. The other half's tests are deselected by name.
collect() {
  uv run pytest -p no:testmon --collect-only -q "${files[@]}" "$@" | grep '^tests/.*::'
}
all=$(collect)
keep=$(awk -v half="$half" '(NR - 1) % 2 == half - 1' <<<"$all")
deselect=()
while IFS= read -r id; do
  deselect+=("--deselect=$id")
done < <(awk -v half="$half" '(NR - 1) % 2 != half - 1' <<<"$all")
# pytest deselects by prefix, so one name can take a longer one with it. Fail rather than skip it.
if [[ $(collect "${deselect[@]}") != "$keep" ]]; then
  echo "shard $shard would lose tests: a test name is a prefix of another" >&2
  exit 1
fi

options=(--testmon-noselect) limits=0
if [[ $suite == related ]]; then
  # Without forceselect, testmon stops selecting as soon as a test is deselected.
  options=(--testmon --testmon-forceselect)
  # testmon picks tests by the code they run. This one only compares imported constants (INV-2), so
  # testmon never picks it when they change.
  # A failure here is reported at the end, so that the other related tests still run.
  [[ $shard != rest-1 ]] || uv run pytest tests/test_client_limits.py || limits=$?
fi
[[ $coverage != true ]] || options+=(--cov --cov-report=)
uv run pytest "${files[@]}" "${deselect[@]}" "${options[@]}"
exit "$limits"
