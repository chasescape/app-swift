#!/bin/bash
# Generate ExportOptions plist for xcodebuild -exportArchive
# Usage:
#   ./tools/generate_export_plist.sh          # development / 测试
#   ./tools/generate_export_plist.sh -p       # app-store / 生产

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/build_util.sh"
load_config

IS_PRODUCTION=0
for arg in "$@"; do
  [ "$arg" = "-p" ] && IS_PRODUCTION=1
done

if [ -z "${TEAM_ID:-}" ]; then
  echo "错误: tools/config.env 中 TEAM_ID 不能为空"
  exit 1
fi

write_plist() {
  local method="$1"
  local style="$2"
  local cert="$3"
  local profile="$4"
  local out="$5"

  if [ -n "$profile" ]; then
    cat > "$out" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>${method}</string>
	<key>teamID</key>
	<string>${TEAM_ID}</string>
	<key>signingStyle</key>
	<string>manual</string>
	<key>signingCertificate</key>
	<string>${cert}</string>
	<key>provisioningProfiles</key>
	<dict>
		<key>${BUNDLE_ID}</key>
		<string>${profile}</string>
	</dict>
	<key>compileBitcode</key>
	<false/>
	<key>stripSwiftSymbols</key>
	<true/>
	<key>destination</key>
	<string>export</string>
</dict>
</plist>
EOF
  else
    cat > "$out" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>${method}</string>
	<key>teamID</key>
	<string>${TEAM_ID}</string>
	<key>signingStyle</key>
	<string>automatic</string>
	<key>compileBitcode</key>
	<false/>
	<key>stripSwiftSymbols</key>
	<true/>
	<key>destination</key>
	<string>export</string>
</dict>
</plist>
EOF
  fi
  echo "已生成: $out (method=${method}, signingStyle=${style})"
}

if [ "$IS_PRODUCTION" -eq 1 ]; then
  write_plist "app-store" \
    "$([ -n "${PROVISIONING_PROFILE_DIST:-}" ] && echo manual || echo automatic)" \
    "Apple Distribution" \
    "${PROVISIONING_PROFILE_DIST:-}" \
    "${PROJECT_ROOT}/ExportDistribution.plist"
else
  write_plist "development" \
    "$([ -n "${PROVISIONING_PROFILE_DEV:-}" ] && echo manual || echo automatic)" \
    "Apple Development" \
    "${PROVISIONING_PROFILE_DEV:-}" \
    "${PROJECT_ROOT}/ExportDevelopment.plist"
fi
