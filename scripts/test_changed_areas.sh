#!/usr/bin/env bash
# Tests for changed_areas.sh. Each case: the changed files as "status path", then what CI must run.
set -euo pipefail
cd "$(dirname "$0")"
status=0

# check <name> <api> <web> <api_suite> <web_suite> [<status> <path>]...
check() {
  local name=$1 expected got
  expected=$(printf 'api=%s\nweb=%s\napi_suite=%s\nweb_suite=%s' "$2" "$3" "$4" "$5")
  shift 5
  got=$(if (($#)); then printf '%s\t%s\n' "$@"; fi | ./changed_areas.sh)
  if [[ $got != "$expected" ]]; then
    echo "FAIL: $name: got $(tr '\n' ' ' <<<"$got")" >&2
    status=1
  fi
}

check "API source" true false related related M apps/api/trail_api/slugs.py
check "new API test" true false related related A apps/api/tests/test_new.py
check "web source" false true related related M apps/web/src/components/ReportForm.tsx
check "browser test" false true related related M e2e/tests/report.spec.ts
check "limits the API test reads" true true full full M apps/web/src/lib/reportLimits.json
check "API lockfile" true false full related M apps/api/uv.lock
check "example reports the web test reads" true true full full M apps/api/tests/fixtures/reports.json
check "other API test data" true false full related M apps/api/tests/fixtures/trails.json
# testmon links no test to a file that only held a docstring, so it can't pick tests for it.
check "API package file" true false full related M apps/api/trail_api/__init__.py
check "pytest fixtures" true false full related M apps/api/tests/conftest.py
check "removed API source" true false full related D apps/api/trail_api/slugs.py
check "web config" false true related full M apps/web/vite.config.ts
check "removed web test" false true related full D apps/web/tests/report.test.ts
check "shared script" true true full full M scripts/smoke_image.sh
check "workflow" true true full full M .github/workflows/ci.yml
check "docs and tracker only" false false related related M docs/ARCHITECTURE.md M README.md M .beads/issues.jsonl
check "source with docs" true false related related M apps/api/trail_api/main.py M CLAUDE.md
check "lockfile after source" true false full related M apps/api/trail_api/main.py M apps/api/uv.lock
check "no files" true true full full

((status == 0)) && echo "changed_areas: all cases pass"
exit $status
