#!/bin/bash

# 从项目文档链接初始化当前项目
# 用法: 在新项目根目录执行 ./tools/claude/continue_new_from_simple.sh http://example.com/project.git

USAGE() {
	cat << EOF
用法：
  在项目根目录执行: $0 项目链接(http开头)

  示例:
    cd /path/to/new_project
    ./tools/claude/continue_new_from_simple.sh http://example.com/project.git
EOF
}

if [ -z "$1" ]; then
  echo "错误: 缺少项目链接参数"
  USAGE
  exit 1
fi

project_link="$1"
if [[ "$project_link" != http* ]]; then
  echo "错误: 参数必须是以 http 开头的项目链接"
  USAGE
  exit 1
fi

if ! command -v project.sh &> /dev/null; then
    echo "错误: project.sh 未安装或不在 PATH 中"
    exit 1
fi

PROJECT_ROOT="$(pwd)"

echo "=========================================="
echo "从链接初始化项目"
echo "链接: $project_link"
echo "项目路径: $PROJECT_ROOT"
echo "=========================================="

# 1. 生成 project.json
echo ""
echo "📋 步骤1: 生成 project.json..."
cd "$PROJECT_ROOT"
project.sh init "$project_link"

app_name=$(grep -o '"App"[[:space:]]*:[[:space:]]*"[^"]*"' project.json | sed 's/"App"[[:space:]]*:[[:space:]]*"\([^"]*\)"/\1/')
echo "✅ 提取 App 名称: $app_name"

# 2. 下载 api_hash.txt 并生成映射
echo ""
echo "🔧 步骤2: 下载 api_hash.txt 并生成映射..."
project.sh api_map
bash tools/map_key.sh api_hash.txt
echo "✅ api_map.dart 生成完成"

# 3. 处理 assets 目录及 A.dart 资源引用
echo ""
echo "📁 步骤3: 处理 assets 目录及资源引用..."
app_name_lower=$(echo "$app_name" | tr '[:upper:]' '[:lower:]')
mv assets/temp_a_2 "assets/${app_name_lower}"
bash tools/claude/update_gen_a.sh
dart run tools/util/rs.dart "assets_temp_a_2_" "assets_${app_name_lower}_" --dirs=lib --extensions=dart
echo "✅ assets 目录及资源引用处理完成"

# 4. 重命名 lib 目录
echo ""
echo "📁 步骤4: 重命名 lib 目录..."
mv lib/temp_a_2 "lib/${app_name_lower}"
echo "✅ lib 目录重命名完成"

# 5. 替换项目引用
echo ""
echo "🔄 步骤5: 替换项目引用..."
dart run tools/util/rs.dart "temp_a_2" "$app_name_lower" --dirs=lib --extensions=dart
sed -i '' "s/name: temp_a_2/name: $app_name_lower/g" pubspec.yaml
sed -i '' "s|assets/temp_a_2/|assets/$app_name_lower/|g" pubspec.yaml
echo "✅ 引用替换完成"

# 6. Git 初始化
echo ""
echo "📌 步骤6: Git 初始化..."
rm -f "assets/${app_name_lower}/.gitkeep"
git init
git add .
git commit -m "feat: init project"
git checkout -b develop
echo "✅ Git 初始化完成"

# 6. 替换项目占位符
echo ""
echo "🔄 步骤6: 替换项目占位符..."
dart run tools/_new/replace_project_placeholders.dart
git add .
git commit -m "feat: 替换包名"

# 7. 替换域名配置
echo ""
echo "🌐 步骤7: 替换域名配置..."
dart run tools/_new/update_main_config.dart
git add .
git commit -m "feat: 替换main文件域名"

# 8. 安装依赖
echo ""
echo "📦 步骤8: 安装依赖..."
flutter pub get && cd ios && pod install && cd ..
echo "✅ 依赖安装完成"

# 9. 生成商店页描述和协议
echo ""
echo "📝 步骤9: 生成商店页描述和协议..."
project.sh generate-app-profile
echo "✅ 商店页描述和协议生成完成"

# 10. 创建代码仓库
echo ""
echo "🚀 步骤10: 创建远程代码仓库..."
project.sh code_up "$app_name"
git add .
git commit -m "feat: 创建代码仓库"

# 11. 重命名项目目录
echo ""
echo "📂 步骤11: 重命名项目目录..."
PARENT_DIR="$(dirname "$PROJECT_ROOT")"
CURRENT_DIR_NAME="$(basename "$PROJECT_ROOT")"
cd "$PARENT_DIR"
mv "$CURRENT_DIR_NAME" "$app_name"
NEW_PROJECT_PATH="$PARENT_DIR/$app_name"
echo "✅ 项目目录重命名: $CURRENT_DIR_NAME -> $app_name"

echo ""
echo "=========================================="
echo "✅ 项目初始化完成！"
echo "项目路径: $NEW_PROJECT_PATH"
echo "项目名称: $app_name"
echo "=========================================="
