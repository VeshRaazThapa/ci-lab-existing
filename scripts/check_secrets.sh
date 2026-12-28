#!/usr/bin/env bash
# Fails when a tracked file holds something that looks like a private key or an access token.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
if git grep -nE 'BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{36}|AKIA[0-9A-Z]{16}' -- ':!scripts/check_secrets.sh'; then
  echo "possible secret found" >&2
  exit 1
fi
