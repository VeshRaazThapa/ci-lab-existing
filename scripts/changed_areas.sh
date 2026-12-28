#!/usr/bin/env bash
# Reads changed files, one per line, and prints which areas they need as GITHUB_OUTPUT lines.
set -euo pipefail

api=false web=false seen=false
while IFS= read -r path; do
  seen=true
  case $path in
    apps/api/*) api=true ;;
    apps/web/* | e2e/*) web=true ;;
    docs/* | *.md) ;;
    *) api=true web=true ;;
  esac
done
[[ $seen == true ]] || api=true web=true
printf 'api=%s\nweb=%s\n' "$api" "$web"
