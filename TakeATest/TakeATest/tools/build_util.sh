#!/bin/bash
# Shared helpers for native UIKit packaging.
# shellcheck disable=SC2034

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# tools/ -> project root
export PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export BUILD_DIR="${PROJECT_ROOT}/build"
export IPA_DIR="${BUILD_DIR}/ipa"
export ARCHIVE_PATH="${BUILD_DIR}/MindLab.xcarchive"

load_config() {
  local conf="${PROJECT_ROOT}/tools/config.env"
  if [ ! -f "$conf" ]; then
    echo "缺少 tools/config.env，请先执行:"
    echo "  cp tools/config.env.example tools/config.env"
    exit 1
  fi
  # shellcheck disable=SC1090
  set -a
  source "$conf"
  set +a

  SCHEME="${SCHEME:-MindLab}"
  PROJECT="${PROJECT:-MindLab.xcodeproj}"
  CONFIGURATION="${CONFIGURATION:-Release}"
  BUNDLE_ID="${BUNDLE_ID:-com.yingzhongshare.mindlab}"
  UPLOAD_TARGET="${UPLOAD_TARGET:-apphost}"
}

# Read MARKETING_VERSION / CURRENT_PROJECT_VERSION / PRODUCT_NAME from pbxproj
read_project_versions() {
  local pbx="${PROJECT_ROOT}/${PROJECT}/project.pbxproj"
  if [ ! -f "$pbx" ]; then
    echo "找不到 ${pbx}"
    exit 1
  fi

  MARKETING_VERSION=$(grep -m1 'MARKETING_VERSION' "$pbx" | sed 's/.*= *//;s/;//;s/ //g' | tr -d '"')
  CURRENT_PROJECT_VERSION=$(grep -m1 'CURRENT_PROJECT_VERSION' "$pbx" | sed 's/.*= *//;s/;//;s/ //g' | tr -d '"')
  PRODUCT_NAME=$(grep -m1 'PRODUCT_NAME = "\$(TARGET_NAME)"' "$pbx" >/dev/null 2>&1 && echo "$SCHEME" || echo "$SCHEME")

  # Prefer Info.plist CFBundleDisplayName / CFBundleName if present
  local info_plist="${PROJECT_ROOT}/MindLab/Info.plist"
  APP_NAME="$SCHEME"
  if [ -f "$info_plist" ]; then
    local n
    n=$(/usr/libexec/PlistBuddy -c "Print :CFBundleDisplayName" "$info_plist" 2>/dev/null || true)
    [ -z "$n" ] && n=$(/usr/libexec/PlistBuddy -c "Print :CFBundleName" "$info_plist" 2>/dev/null || true)
    [ -n "$n" ] && APP_NAME="$n"
  fi

  MARKETING_VERSION="${MARKETING_VERSION:-1.0}"
  CURRENT_PROJECT_VERSION="${CURRENT_PROJECT_VERSION:-1}"
  export MARKETING_VERSION CURRENT_PROJECT_VERSION APP_NAME PRODUCT_NAME
}

ensure_clean_git_or_confirm() {
  if [ -n "$(git -C "$PROJECT_ROOT" status --porcelain 2>/dev/null)" ]; then
    echo "工作区有未提交改动，打包前请确认。"
    read -r -p "是否继续？(y/n) " yn
    case "$yn" in
      [yY]*) ;;
      *) exit 1 ;;
    esac
  fi
}

build_update_description() {
  local build_date git_branch git_commit git_author git_message
  build_date=$(date '+%Y-%m-%d %H:%M:%S')
  git_branch=$(git -C "$PROJECT_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
  git_commit=$(git -C "$PROJECT_ROOT" rev-parse --short HEAD 2>/dev/null || echo "unknown")
  git_author=$(git -C "$PROJECT_ROOT" log -1 --pretty=format:'%an' 2>/dev/null || echo "unknown")
  git_message=$(git -C "$PROJECT_ROOT" log -1 --pretty=format:'%s' 2>/dev/null || echo "unknown")

  UPDATE_DESCRIPTION="提交信息: ${git_message}
版本: ${MARKETING_VERSION} (${CURRENT_PROJECT_VERSION})
构建时间: ${build_date}
分支: ${git_branch}
提交: ${git_commit}
提交者: ${git_author}"
  export UPDATE_DESCRIPTION
}

find_ipa() {
  local ipa
  ipa=$(find "$IPA_DIR" -maxdepth 1 -name '*.ipa' -type f | head -1)
  if [ -z "$ipa" ] || [ ! -f "$ipa" ]; then
    echo "错误: 未找到 IPA，目录: $IPA_DIR"
    exit 1
  fi
  echo "$ipa"
}

print_banner() {
  echo "================================"
  echo "$*"
  echo "================================"
}
