#!/usr/bin/env bash
# Fails when a relative link in a Markdown file points at a file that doesn't exist.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
status=0
while IFS= read -r file; do
  while IFS= read -r link; do
    target=$(dirname "$file")/${link%%#*}
    if [[ ! -e $target ]]; then
      echo "$file: broken link $link" >&2
      status=1
    fi
  done < <(grep -oE '\]\([^)]+\)' "$file" | sed -E 's/^\]\(|\)$//g' | grep -vE '^(https?:|#|mailto:)' || true)
done < <(git ls-files '*.md')
[[ $status -eq 0 ]] && echo "links are fine"
exit $status
