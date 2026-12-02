#!/bin/bash
# 以当前 UIKit 工程为模版，快速创建新项目。
# 用法:
#   ./tools/new_project.sh MyNewApp
#   ./tools/new_project.sh MyNewApp com.company.mynewapp

set -euo pipefail

USAGE() {
  cat <<EOF
用法:
  $0 <新项目名> [BundleID]

示例:
  $0 MoodKit
  $0 MoodKit com.xmiles.moodkit

说明:
  - 在当前仓库的上一级目录创建 ../<新项目名>
  - 复制本模版工程并替换显示名 / Scheme / BundleID 占位
  - 不复制 .git / build / tools/config.env
EOF
}

if [ -z "${1:-}" ]; then
  USAGE
  exit 1
fi

NEW_NAME="$1"
NEW_BUNDLE_ID="${2:-com.example.${NEW_NAME}}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PARENT="$(cd "${SRC_ROOT}/.." && pwd)"
DEST="${PARENT}/${NEW_NAME}"

if [ -e "$DEST" ]; then
  echo "目标已存在: $DEST"
  exit 1
fi

echo "从模版创建: $DEST"
mkdir -p "$DEST"

# 复制核心工程文件（排除构建产物与本地密钥）
rsync -a \
  --exclude '.git' \
  --exclude 'build' \
  --exclude 'DerivedData' \
  --exclude 'tools/config.env' \
  --exclude 'ExportDevelopment.plist' \
  --exclude 'ExportDistribution.plist' \
  --exclude 'xcuserdata' \
  "${SRC_ROOT}/" "${DEST}/"

# 重命名 Xcode 工程与源码目录
if [ -d "${DEST}/MindLab.xcodeproj" ]; then
  mv "${DEST}/MindLab.xcodeproj" "${DEST}/${NEW_NAME}.xcodeproj"
fi
if [ -d "${DEST}/MindLab" ]; then
  mv "${DEST}/MindLab" "${DEST}/${NEW_NAME}"
fi

# 文本替换（谨慎：仅常见标识）
replace_in_tree() {
  local from="$1"
  local to="$2"
  # macOS sed
  find "$DEST" -type f \( \
    -name '*.swift' -o -name '*.plist' -o -name '*.pbxproj' -o -name '*.md' \
    -o -name '*.sh' -o -name '*.example' -o -name '*.json' \
  \) -print0 | while IFS= read -r -d '' f; do
    if grep -q "$from" "$f" 2>/dev/null; then
      sed -i '' "s/${from}/${to}/g" "$f"
    fi
  done
}

replace_in_tree "MindLab" "$NEW_NAME"
replace_in_tree "com.yingzhongshare.mindlab" "$NEW_BUNDLE_ID"

# 刷新 config example
if [ -f "${DEST}/tools/config.env.example" ]; then
  sed -i '' "s/^SCHEME=.*/SCHEME=${NEW_NAME}/" "${DEST}/tools/config.env.example"
  sed -i '' "s/^PROJECT=.*/PROJECT=${NEW_NAME}.xcodeproj/" "${DEST}/tools/config.env.example"
  sed -i '' "s/^BUNDLE_ID=.*/BUNDLE_ID=${NEW_BUNDLE_ID}/" "${DEST}/tools/config.env.example"
fi

chmod +x "${DEST}"/*.sh "${DEST}/tools"/*.sh "${DEST}/tools/_upload"/*.sh 2>/dev/null || true

cd "$DEST"
git init >/dev/null
git add .
git commit -m "feat: init ${NEW_NAME} from UIKit template" >/dev/null
git checkout -b develop >/dev/null 2>&1 || true

cat <<EOF

✓ 新项目已创建: ${DEST}

下一步:
  1. cd ${DEST}
  2. cp tools/config.env.example tools/config.env
  3. 填 TEAM_ID / 上传密钥
  4. open ${NEW_NAME}.xcodeproj
  5. 按业务改 Features/，复用 Core / CommonUI / Domain / Services

EOF
