#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_TAR="${ROOT_DIR}/skills.tar"

mkdir -p "${ROOT_DIR}/skills"
ssh a100 ssh login002 'tar -C /data/home/zy/.codex/skills --exclude=.system -cf - .' > "${TMP_TAR}"
tar -C "${ROOT_DIR}/skills" -xf "${TMP_TAR}"
rm -f "${TMP_TAR}"
