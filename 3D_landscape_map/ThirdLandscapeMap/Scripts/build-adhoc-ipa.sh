#!/bin/bash
# Ad Hoc 内测包：手动签名，不依赖 Xcode 登录 Apple ID。
# 用法：
#   ./Scripts/build-adhoc-ipa.sh
#   PROFILE_SRC=~/Desktop/p12+profile/xxx.mobileprovision ./Scripts/build-adhoc-ipa.sh
#   CONFIGURATION=Release ./Scripts/build-adhoc-ipa.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE_SRC="${PROFILE_SRC:-$HOME/Desktop/p12+profile/ThirdLandscapeMap_AdHoc_InternalTest_2026-06-15.mobileprovision}"
CONFIGURATION="${CONFIGURATION:-Debug}"
SCHEME="${SCHEME:-ThirdLandscapeMap}"
ARCHIVE_PATH="${ARCHIVE_PATH:-$ROOT/build/ThirdLandscapeMap-${CONFIGURATION}.xcarchive}"
EXPORT_PATH="${EXPORT_PATH:-$ROOT/build/ipa-adhoc-${CONFIGURATION}}"

install_provisioning_profile() {
  local src="$1"
  [[ -f "$src" ]] || {
    echo "描述文件不存在: $src"
    echo "请把 .mobileprovision 放到上述路径，或通过 PROFILE_SRC= 指定。"
    exit 1
  }

  local uuid
  uuid="$(security cms -D -i "$src" 2>/dev/null | plutil -extract UUID raw - 2>/dev/null || true)"
  [[ -n "$uuid" ]] || {
    echo "无法从描述文件解析 UUID: $src"
    exit 1
  }

  mkdir -p "$HOME/Library/MobileDevice/Provisioning Profiles"
  cp "$src" "$HOME/Library/MobileDevice/Provisioning Profiles/${uuid}.mobileprovision"
  echo "已安装描述文件 UUID=${uuid}"
}

install_provisioning_profile "$PROFILE_SRC"

cd "$ROOT"
pod install

xcodebuild archive \
  -workspace ThirdLandscapeMap.xcworkspace \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE_PATH"

xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist "$ROOT/Scripts/ExportOptions-adhoc.plist"

echo "Ad Hoc IPA exported to: $EXPORT_PATH"
