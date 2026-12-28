#!/usr/bin/env bash
# Fails when a tracked text file has trailing spaces.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
if git grep -nIE '[[:blank:]]+$' -- ':!*.lock' ':!*-lock.json'; then
  echo "trailing spaces found" >&2
  exit 1
fi
