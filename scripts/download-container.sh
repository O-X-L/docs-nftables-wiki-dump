#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

IMAGE="localhost/docs-nftables-wiki-dump"
UID_GID="$(id -u):$(id -g)"

cd "${REPO_DIR}"

# make sure the output dir exists and is owned by the current user
# (otherwise the bind-mount would be created as root and be unwritable)
mkdir -p dump

echo "### BUILDING ###"
docker build --network=host -t "${IMAGE}" .

echo "### RUNNING ###"
docker run --rm \
  --network=host \
  --user "${UID_GID}" \
  -e XDG_CACHE_HOME=/tmp \
  -v "${REPO_DIR}/dump:/app/dump" \
  "${IMAGE}"

echo "### FIXING OWNERSHIP ###"
chown -R "${UID_GID}" dump/

echo "### DONE ###"
