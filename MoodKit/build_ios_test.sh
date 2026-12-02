#!/bin/bash
# 测试包：Archive (development) → 上传 AppHost / 蒲公英
# 用法: ./build_ios_test.sh

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${ROOT}/tools/build_util.sh"
load_config

ensure_clean_git_or_confirm

print_banner "UIKit 测试打包"
"${ROOT}/tools/archive_ipa.sh"

case "${UPLOAD_TARGET}" in
  apphost)
    "${ROOT}/tools/upload_apphost.sh"
    ;;
  pgyer)
    "${ROOT}/tools/upload_pgyer.sh"
    ;;
  both)
    "${ROOT}/tools/upload_apphost.sh"
    "${ROOT}/tools/upload_pgyer.sh"
    ;;
  none)
    echo "跳过上传 (UPLOAD_TARGET=none)"
    open "${IPA_DIR}" 2>/dev/null || true
    ;;
  *)
    echo "未知 UPLOAD_TARGET=${UPLOAD_TARGET}，支持: apphost|pgyer|both|none"
    exit 1
    ;;
esac

print_banner "测试打包流程结束"
