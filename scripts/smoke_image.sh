#!/usr/bin/env bash
# Starts an API image and waits until it answers. Usage: smoke_image.sh <image>
set -euo pipefail
container=$(docker run --detach --publish 8000:8000 "$1")
trap 'docker rm --force "$container" >/dev/null' EXIT
for _ in $(seq 30); do
  if curl --silent --fail http://localhost:8000/health; then
    exit 0
  fi
  sleep 1
done
docker logs "$container" >&2
exit 1
