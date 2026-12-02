#!/bin/bash
# Upload IPA to AppHost (rewrite of Flutter tools/upload.sh for native paths).

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/build_util.sh"
load_config
read_project_versions
build_update_description

TOKEN="${APPHOST_TOKEN:-}"
BASE_URL="${APPHOST_BASE_URL:-}"
PUBLIC_BASE_URL="${APPHOST_PUBLIC_BASE_URL:-}"
PLAT_NAME="${APPHOST_PLAT_NAME:-ios}"
PLAT_NAME_CN="${APPHOST_PLAT_NAME_CN:-测试服}"

if [ -z "$TOKEN" ] || [ -z "$BASE_URL" ]; then
  echo "错误: 请在 tools/config.env 配置 APPHOST_TOKEN / APPHOST_BASE_URL"
  exit 1
fi

IPA_PATH="$(find_ipa)"
APP_NAME="${APP_NAME:-$SCHEME}"

echo "检测到 IPA: ${IPA_PATH}"
echo "版本: ${MARKETING_VERSION} (${CURRENT_PROJECT_VERSION})"
echo "更新说明:"
echo "$UPDATE_DESCRIPTION"

print_banner "上传到 AppHost"

echo "步骤 1/3: 创建/获取应用..."
app_response=$(curl -s --form token="$TOKEN" \
  --form name="$APP_NAME" \
  "$BASE_URL/api/apps")
echo "应用响应: $app_response"
app_id=$(echo "$app_response" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
if [ -z "$app_id" ]; then
  echo "✗ 获取应用 ID 失败"
  exit 1
fi
echo "✓ 应用 ID: $app_id"

echo "步骤 2/3: 创建/获取渠道..."
plat_response=$(curl -s --form token="$TOKEN" \
  --form app_id="$app_id" \
  --form name="$PLAT_NAME_CN" \
  --form plat_name="$PLAT_NAME" \
  --form pkg_uniq=false \
  "$BASE_URL/api/plats")
echo "渠道响应: $plat_response"
plat_id=$(echo "$plat_response" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
if [ -z "$plat_id" ]; then
  echo "✗ 获取渠道 ID 失败"
  exit 1
fi
echo "✓ 渠道 ID: $plat_id"

echo "步骤 3/3: 上传 IPA..."
pkg_response=$(curl -s --form token="$TOKEN" \
  --form plat_id="$plat_id" \
  --form file="@${IPA_PATH}" \
  "$BASE_URL/api/pkgs")
echo "上传响应: $pkg_response"

if echo "$pkg_response" | grep -qi "error\|fail\|错误"; then
  echo "✗ 上传可能失败，请检查返回信息"
  exit 1
fi

echo "✓ 上传成功"
pkg_id=$(echo "$pkg_response" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
if [ -n "$pkg_id" ] && [ -n "$PUBLIC_BASE_URL" ]; then
  pkg_url="${PUBLIC_BASE_URL}/pkgs/${pkg_id}"
  echo "包详情链接: $pkg_url"
  if command -v pbcopy >/dev/null 2>&1; then
    echo "$pkg_url" | pbcopy
    echo "✓ 链接已复制到粘贴板"
  fi
fi
