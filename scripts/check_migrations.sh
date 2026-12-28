#!/usr/bin/env bash
# Usage: check_migrations.sh numbers | merged <base>
#   numbers: every migration has its own number, without gaps.
#   merged:  a migration that is already on the base is not edited or removed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
dir=apps/api/migrations
case ${1:-} in
  numbers)
    expected=1
    for file in "$dir"/*.sql; do
      number=$(basename "$file" | cut -d_ -f1)
      if [[ $((10#$number)) -ne $expected ]]; then
        echo "expected migration $expected, found $file" >&2
        exit 1
      fi
      expected=$((expected + 1))
    done
    ;;
  merged)
    changed=$(git diff --name-only --diff-filter=MDR "$2...HEAD" -- "$dir")
    if [[ -n $changed ]]; then
      echo "merged migrations must not change: $changed" >&2
      exit 1
    fi
    ;;
  *) echo "usage: $0 numbers | merged <base>" >&2; exit 2 ;;
esac
