#!/bin/bash
# Upload latest IPA to Pgyer (蒲公英).

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/build_util.sh"
load_config
read_project_versions
build_update_description

if [ -z "${PGYER_API_KEY:-}" ]; then
  echo "错误: 请在 tools/config.env 配置 PGYER_API_KEY"
  exit 1
fi

IPA_PATH="$(find_ipa)"
ARGS=(-k "$PGYER_API_KEY" -d "$UPDATE_DESCRIPTION")

if [ -n "${PGYER_INSTALL_TYPE:-}" ]; then
  ARGS+=(-t "$PGYER_INSTALL_TYPE")
fi
if [ "${PGYER_INSTALL_TYPE:-}" = "2" ] && [ -n "${PGYER_PASSWORD:-}" ]; then
  ARGS+=(-p "$PGYER_PASSWORD")
fi

print_banner "上传到蒲公英"
"${SCRIPT_DIR}/_upload/pgyer_upload.sh" "${ARGS[@]}" "$IPA_PATH"
