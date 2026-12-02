#!/bin/bash

# ==================================================
# 图片无损压缩脚本
# 支持JPEG和PNG格式图片的无损压缩
# 依赖工具：jpegoptim, optipng
# ==================================================

USAGE() {
	# 显示帮助信息的函数
	cat << EOF
用法： $0 image_path
示例： $0 /path/to/image.jpg
       $0 -d /path/to/image.png

功能：无损压缩图片，支持jpg/jpeg和png格式
      - 对jpg使用jpegoptim进行无损压缩
      - 对png使用optipng进行无损压缩
EOF
}

# 提供安装依赖工具的帮助信息
INSTALL_HELP() {
    echo "安装依赖工具的方法："
    echo "  macOS (使用Homebrew):"
    echo "    brew install jpegoptim optipng"
}


# 检查是否提供了图片路径
if [ -z "$1" ]; then
  echo "错误：请提供需要压缩的图片路径"
  USAGE
  exit 1
fi

image_path="$1"

# 检查是否安装了jpegoptim
if ! command -v jpegoptim &> /dev/null; then
  echo "错误：未安装jpegoptim，请先安装"
  INSTALL_HELP
  exit 1
fi

# 检查是否安装了optipng
if ! command -v optipng &> /dev/null; then
  echo "错误：未安装optipng，请先安装"
  INSTALL_HELP
  exit 1
fi

# 检查文件是否存在
if [ ! -f "$image_path" ]; then
  echo "错误：文件 '$image_path' 不存在"
  exit 1
fi

# 提取文件扩展名并转为小写，用于判断图片类型
file_extension="${image_path##*.}"
file_extension_lower=$(echo "$file_extension" | tr '[:upper:]' '[:lower:]')

# 获取文件大小
file_size_before=$(ls -l "$image_path" | awk '{print $5}')

# 根据图片类型进行不同的处理
# 如果压缩后的文件大小不小于原文件大小，则不进行压缩
new_tmp_image_path="${image_path}.tmp"

if [ "$file_extension_lower" = "jpg" ] || [ "$file_extension_lower" = "jpeg" ]; then
  echo "正在无损压缩JPEG图片: $image_path"
  cp "$image_path" "$new_tmp_image_path"
  # jpegoptim参数说明:
  # --strip-all: 移除所有元数据（EXIF、备注等）以减小文件大小
  # --preserve: 保留图像质量（无损模式）
  # --all-progressive: 将图片转换为渐进式JPEG，有助于网页加载时逐步显示
  jpegoptim --strip-all --preserve --all-progressive "$new_tmp_image_path"
  file_size_after=$(ls -l "$new_tmp_image_path" | awk '{print $5}')

elif [ "$file_extension_lower" = "png" ]; then
  echo "正在无损压缩PNG图片: $image_path"
  cp "$image_path" "$new_tmp_image_path"

    # optipng参数说明:
  # -o2: 设置优化级别为2（范围0-7），平衡压缩率和处理时间
  # 无损压缩，不会改变图像质量和透明度
  optipng -o2 "$new_tmp_image_path"
  file_size_after=$(ls -l "$new_tmp_image_path" | awk '{print $5}')

else
  echo "不支持的图片格式: $file_extension_lower"
  echo "仅支持 jpg/jpeg 和 png 格式"
  exit 1
fi


# file_size_after和file_size_before 转换数字 进行比较


if [ "$file_size_after" -ge "$file_size_before" ]; then
  # 压缩后文件大小不小于原文件大小，不进行压缩"
  rm -f "$new_tmp_image_path"
  exit 0
else

  file_size_before_human=$(ls -hl "$image_path" | awk '{print $5}')
  file_size_after_human=$(ls -hl "$new_tmp_image_path" | awk '{print $5}')
  mv "$new_tmp_image_path" "$image_path"
  echo "压缩结果: $image_path $file_size_before_human -> $file_size_after_human"
fi




