#!/bin/bash

# 检查未使用的 Flutter 第三方库
# 
# 使用方法:
#   ./tools/check_unused.sh            # 普通模式
#   ./tools/check_unused.sh --verbose  # 详细模式
#   ./tools/check_unused.sh --include-dev  # 包括 dev_dependencies

# 获取项目根目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_ROOT"

echo "🔍 检查未使用的 Flutter 第三方库..."
echo ""

dart tools/util/check_unused_deps.dart "$@"
