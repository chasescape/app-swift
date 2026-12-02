#!/bin/bash

# create new project
# 用法: ./tools/claude/simple_new.sh 新项目名 生成路径
# 例如: ./tools/claude/simple_new.sh MyNewApp /path/to/destination

USAGE() {
	cat << EOF
用法：
  $0 新项目名 生成路径

  示例:
    $0 MyNewApp /path/to/destination

参数说明:
  新项目名   - 新App的名称，如 MyNewApp
  生成路径   - 新项目生成的目标路径，如 /path/to/destination
EOF
}

# 检查参数
if [ -z "$1" ] || [ -z "$2" ]; then
  echo "错误: 缺少必要参数"
  USAGE
  exit 1
fi

NEW_PROJECT_NAME="$1"
OUTPUT_PATH="$2"

# 获取脚本所在的项目根目录 (tools/claude -> temp_a_2)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# 去除路径末尾的斜杠
OUTPUT_PATH="${OUTPUT_PATH%/}"

# 检查输出路径
if [ ! -d "$OUTPUT_PATH" ]; then
  mkdir -p "$OUTPUT_PATH"
  FULL_OUTPUT_PATH="$OUTPUT_PATH"
elif [ -f "$OUTPUT_PATH/pubspec.yaml" ]; then
  echo "错误: 生成路径已包含项目: $OUTPUT_PATH"
  exit 1
else
  FULL_OUTPUT_PATH="$OUTPUT_PATH"
fi

echo "=========================================="
echo "开始创建新项目: $NEW_PROJECT_NAME"
echo "生成路径: $FULL_OUTPUT_PATH"
echo "=========================================="

# 1. 使用 git archive 导出整个 temp_a_2 项目
TEMP_TAR="${FULL_OUTPUT_PATH}/${NEW_PROJECT_NAME}.tar"

echo "📦 导出当前项目模板..."
cd "$PROJECT_ROOT"
git archive --format tar -o "$TEMP_TAR" HEAD

if [ $? -ne 0 ]; then
  echo "错误: git archive 失败"
  exit 1
fi

# 2. 解压到目标目录
echo "📂 解压项目文件..."
cd "$FULL_OUTPUT_PATH"
tar xf "$TEMP_TAR"
rm "$TEMP_TAR"

# 3. 初始化项目
echo "🔧 初始化项目配置..."
"${FULL_OUTPUT_PATH}/tools/init_project.sh" simple_new_by_claude

# 4. 完成
echo ""
echo "✅ 项目创建成功！"
echo ""
echo "后续步骤:"
echo "  cd $FULL_OUTPUT_PATH"
echo "  ./tools/claude/continue_new_from_simple.sh <项目链接>"
