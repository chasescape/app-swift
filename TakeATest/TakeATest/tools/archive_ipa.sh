#!/bin/bash
# Archive + export IPA for native UIKit (xcodebuild).
# Usage:
#   ./tools/archive_ipa.sh            # test / development
#   ./tools/archive_ipa.sh -p         # product / app-store

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/build_util.sh"
load_config
read_project_versions

IS_PRODUCTION=0
for arg in "$@"; do
  [ "$arg" = "-p" ] && IS_PRODUCTION=1
done

print_banner "UIKit Archive"
echo "Scheme:        ${SCHEME}"
echo "Configuration: ${CONFIGURATION}"
echo "Version:       ${MARKETING_VERSION} (${CURRENT_PROJECT_VERSION})"
echo "Bundle ID:     ${BUNDLE_ID}"

mkdir -p "$BUILD_DIR" "$IPA_DIR"
rm -rf "$ARCHIVE_PATH"
rm -rf "${IPA_DIR:?}/"*

if [ "$IS_PRODUCTION" -eq 1 ]; then
  "${SCRIPT_DIR}/generate_export_plist.sh" -p
  EXPORT_PLIST="${PROJECT_ROOT}/ExportDistribution.plist"
else
  "${SCRIPT_DIR}/generate_export_plist.sh"
  EXPORT_PLIST="${PROJECT_ROOT}/ExportDevelopment.plist"
fi

DESTINATION="generic/platform=iOS"

if [ -n "${WORKSPACE:-}" ]; then
  ARCHIVE_CMD=(xcodebuild -workspace "${PROJECT_ROOT}/${WORKSPACE}" -scheme "$SCHEME")
else
  ARCHIVE_CMD=(xcodebuild -project "${PROJECT_ROOT}/${PROJECT}" -scheme "$SCHEME")
fi

print_banner "1/2 Archive"
"${ARCHIVE_CMD[@]}" \
  -configuration "$CONFIGURATION" \
  -destination "$DESTINATION" \
  -archivePath "$ARCHIVE_PATH" \
  clean archive \
  CODE_SIGN_STYLE=Automatic \
  DEVELOPMENT_TEAM="${TEAM_ID}" \
  PRODUCT_BUNDLE_IDENTIFIER="${BUNDLE_ID}"

print_banner "2/2 Export IPA"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$IPA_DIR" \
  -exportOptionsPlist "$EXPORT_PLIST"

IPA_PATH="$(find_ipa)"
print_banner "完成"
echo "IPA: $IPA_PATH"
ls -lh "$IPA_PATH"
