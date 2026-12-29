#!/usr/bin/env bash
# Reads `git diff --name-status --no-renames` and prints, as GITHUB_OUTPUT lines, which areas the
# change needs and whether each area can run only the related tests or needs its full suite.
set -euo pipefail

api=false web=false api_suite=related web_suite=related seen=false
while IFS=$'\t' read -r change path; do
  seen=true
  case $path in
    # The web form's limits. An API test reads this file, and no test selector can see that.
    apps/web/src/lib/reportLimits.json) api=true web=true api_suite=full web_suite=full ;;
    # The example reports. A web test reads this file too.
    apps/api/tests/fixtures/reports.json) api=true web=true api_suite=full web_suite=full ;;
    apps/api/*)
      api=true
      # Related tests are picked from the code each test ran, so only Python code can be traced.
      case $change:$path in
        # A package file that only held a docstring is linked to no test.
        D:* | */conftest.py | */__init__.py) api_suite=full ;;
        *:apps/api/trail_api/*.py | *:apps/api/tests/*.py) ;;
        *) api_suite=full ;;
      esac
      ;;
    apps/web/*)
      web=true
      case $change:$path in
        D:*) web_suite=full ;;
        *:apps/web/src/*.ts | *:apps/web/src/*.tsx | *:apps/web/tests/*.ts | *:apps/web/tests/*.tsx) ;;
        *) web_suite=full ;;
      esac
      ;;
    e2e/*) web=true ;;
    docs/* | *.md | .beads/*) ;;
    *) api=true web=true api_suite=full web_suite=full ;;
  esac
done
[[ $seen == true ]] || api=true web=true api_suite=full web_suite=full
printf 'api=%s\nweb=%s\napi_suite=%s\nweb_suite=%s\n' "$api" "$web" "$api_suite" "$web_suite"
