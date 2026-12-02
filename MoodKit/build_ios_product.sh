#!/bin/bash
# 生产包：Archive (app-store) → 打开 IPA 目录（默认不自动上传）
# 用法: ./build_ios_product.sh
# 可选环境变量: UPLOAD_PRODUCT=pgyer  生产包也上传蒲公英

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${ROOT}/tools/build_util.sh"
load_config

# 与 Flutter 脚本一致：生产机标记 ~/.qisi1v1/product_machine
root_config_dir="${HOME}/.qisi1v1"
product_machine_flag_file="${root_config_dir}/product_machine"
if [ ! -f "${product_machine_flag_file}" ]; then
  echo "提示: 未检测到打包机标记 ${product_machine_flag_file}"
  read -r -p "仍要继续生产打包？(y/n) " yn
  case "$yn" in
    [yY]*) ;;
    *) exit 4 ;;
  esac
fi

ensure_clean_git_or_confirm

print_banner "UIKit 生产打包"
"${ROOT}/tools/archive_ipa.sh" -p

case "${UPLOAD_PRODUCT:-none}" in
  pgyer)
    "${ROOT}/tools/upload_pgyer.sh"
    ;;
  apphost)
    "${ROOT}/tools/upload_apphost.sh"
    ;;
  none|*)
    echo "生产包默认不上传。设置 UPLOAD_PRODUCT=pgyer 可上传。"
    open "${IPA_DIR}" 2>/dev/null || true
    ;;
esac

print_banner "生产打包流程结束"
echo "IPA 目录: ${IPA_DIR}"
