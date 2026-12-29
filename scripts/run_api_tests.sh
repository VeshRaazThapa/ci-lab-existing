#!/usr/bin/env bash
# Runs one shard of the API tests. Usage: run_api_tests.sh greedy|order|rest related|full true|false
# The last argument asks for coverage data.
set -euo pipefail
cd "$(dirname "$0")/../apps/api"
shard=$1 suite=$2 coverage=$3

greedy=tests/test_route_planner_greedy.py order=tests/test_route_planner_order.py
# The slow route-planner files get a shard each. "rest" takes every other file, new ones too.
case $shard in
  greedy) files=("$greedy") ;;
  order) files=("$order") ;;
  rest) files=("--ignore=$greedy" "--ignore=$order") ;;
  *) echo "unknown shard: $shard" >&2; exit 2 ;;
esac

options=(--testmon-noselect) limits=0
if [[ $suite == related ]]; then
  options=(--testmon)
  # testmon picks tests by the code they run. This one only compares imported constants (INV-2), so
  # testmon never picks it when they change.
  # A failure here is reported at the end, so that the other related tests still run.
  [[ $shard != rest ]] || uv run pytest tests/test_client_limits.py || limits=$?
fi
[[ $coverage != true ]] || options+=(--cov --cov-report=)
uv run pytest "${files[@]}" "${options[@]}"
exit "$limits"
