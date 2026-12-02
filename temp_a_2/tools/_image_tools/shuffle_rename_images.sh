#!/bin/bash

# 随机打乱图片并重命名，然后移动到assets目录并生成代码
# 用法: ./shuffle_rename_images.sh [项目名]
# 默认项目名: 当前目录名

# 获取当前工作目录
BASE_DIR="$(pwd)"
# 获取当前目录名作为默认项目名
DEFAULT_PROJECT_NAME="$(basename "$BASE_DIR")"
# 如果传入参数则使用参数，否则使用当前目录名
PROJECT_NAME="${1:-$DEFAULT_PROJECT_NAME}"
IMG_DIR="$BASE_DIR/img_output"
ASSETS_DIR="$BASE_DIR/assets/$PROJECT_NAME"
DART_SCRIPT="$BASE_DIR/tools/workflow/update_gen_a.dart"

echo "📁 开始处理图片..."
echo "📦 项目名称: $PROJECT_NAME"
echo ""

# 切换到图片目录
cd "$IMG_DIR" || exit 1

# 获取所有PNG图片
images=($(ls *.png 2>/dev/null))

total=${#images[@]}
if [[ $total -eq 0 ]]; then
  echo "⚠️  没有找到图片文件"
  exit 0
fi

echo "📊 找到 $total 张图片"
echo ""
echo "📋 原始文件列表:"
idx=1
for img in "${images[@]}"; do
  echo "   $idx. $img"
  ((idx++))
done

echo ""
echo "🔀 随机打乱后的顺序:"

# 使用perl进行随机打乱（macOS兼容）
shuffled=($(printf "%s\n" "${images[@]}" | perl -MList::Util=shuffle -e 'print shuffle <STDIN>'))

idx=1
for img in "${shuffled[@]}"; do
  echo "   $idx. $img"
  ((idx++))
done

echo ""
echo "🔄 开始重命名..."

# 创建临时目录
tmp_dir=".tmp_rename_$$"
mkdir -p "$tmp_dir"

# 第一步：复制到临时目录并重命名
counter=1
for img in "${shuffled[@]}"; do
  cp "$img" "$tmp_dir/$counter.png"
  echo "   $img → $counter.png"
  ((counter++))
done

# 第二步：删除原图并复制回来
rm -f *.png
cp "$tmp_dir"/*.png .
rm -rf "$tmp_dir"

echo ""
echo "✅ 重命名完成！"

# 创建assets目录
echo ""
echo "📦 创建assets目录..."
mkdir -p "$ASSETS_DIR"

# 移动图片到assets目录
echo "🚚 移动图片到 $ASSETS_DIR ..."
counter=1
for img in *.png; do
  mv "$img" "$ASSETS_DIR/$img"
  echo "   移动: $img"
  ((counter++))
done

echo ""
echo "✅ 图片移动完成！"
echo "📍 图片位置: $ASSETS_DIR/"

# 调用dart脚本生成代码
echo ""
echo "🔧 调用dart脚本生成代码..."
cd "$BASE_DIR"

if [[ -f "$DART_SCRIPT" ]]; then
  dart "$DART_SCRIPT"
  echo ""
  echo "✅ Dart脚本执行完成！"
else
  echo "⚠️  未找到dart脚本: $DART_SCRIPT"
fi

echo ""
echo "🎉 全部处理完成！"
echo "📊 共处理 $total 张图片"
echo "📍 图片位置: $ASSETS_DIR/"
