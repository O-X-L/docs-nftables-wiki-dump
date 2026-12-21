#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# -- config ---------------------------------------------------------------
# Base-URL of the MediaWiki instance.
WIKI_URL="${WIKI_URL:-https://wiki.nftables.org/wiki-nftables}"
# -------------------------------------------------------------------------

OUT_MW="${REPO_DIR}/dump/mw"
OUT_MD="${REPO_DIR}/dump/md"
OUT_RST="${REPO_DIR}/dump/rst"

if ! command -v download-mediawiki >/dev/null; then
  echo "ERROR: 'download-mediawiki' CLI not found." >&2
  echo "       Install it via: python3 -m pip install 'download-mediawiki>=1.0.2'" >&2
  exit 1
fi

if ! command -v pandoc >/dev/null; then
  echo "ERROR: 'pandoc' CLI not found." >&2
  echo "       Install it via: apt install pandoc" >&2
  exit 1
fi

echo "### CLEANING ###"
rm -rf "${OUT_MW}" "${OUT_MD}" "${OUT_RST}"
mkdir -p "${OUT_MW}"

echo "### DOWNLOADING + CONVERTING ###"
download-mediawiki \
  --url "${WIKI_URL}" \
  --out-dir "${OUT_MW}" \
  --anubis-fetch \
  --convert-to-md \
  --convert-to-rst

echo "### REORGANIZING (md/rst) ###"
mkdir -p "${OUT_MD}" "${OUT_RST}"

shopt -s nullglob
for ns_dir in "${OUT_MW}"/*/; do
  ns="$(basename "${ns_dir}")"
  mkdir -p "${OUT_MD}/${ns}" "${OUT_RST}/${ns}"

  find "${ns_dir}" -maxdepth 1 -type f -name '*.md' -exec mv -t "${OUT_MD}/${ns}/" {} +
  find "${ns_dir}" -maxdepth 1 -type f -name '*.rst' -exec mv -t "${OUT_RST}/${ns}/" {} +
done

echo "### DONE ###"
