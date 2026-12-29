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

options=(--testmon-noselect) limits=0
if [[ $suite == related ]]; then
  options=(--testmon)
  # testmon picks tests by the code they run. This one only compares imported constants (INV-2), so
  # testmon never picks it when they change.
  # A failure here is reported at the end, so that the other related tests still run.
  [[ $shard != rest-1 ]] || uv run pytest tests/test_client_limits.py || limits=$?
fi
[[ $coverage != true ]] || options+=(--cov --cov-report=)
# tests/conftest.py keeps this half of the group's tests.
TEST_HALF=$half uv run pytest "${files[@]}" "${options[@]}"
exit "$limits"
