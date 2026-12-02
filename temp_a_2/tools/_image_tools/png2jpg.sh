#!/bin/bash

# ==================================================================================
# 脚本名称: png2jpg.sh
# 脚本描述: 将PNG图片转换为JPG格式并进行优化
# 功能:     1. 检查必要的依赖工具(ffmpeg, jpegoptim, imagemagick)
#           2. 分析图像类型，判断是否适合转换为JPG
#           3. 将适合的PNG图片转换为高质量JPG
#           4. 优化JPG图片(去除元数据，保留原质量)
#           5. 显示转换前后的文件大小对比
#           6. 可选择是否删除原PNG文件
# 用法:     ./png2jpg.sh [-d] [-h] [-f] image_path
#       或: ./png2jpg.sh image_path [-d] [-h] [-f]
# 参数:     -d  转换后删除原始PNG文件
#           -h  显示帮助信息
#           -f  强制转换，跳过图像类型分析
# ==================================================================================

USAGE() {
	# 显示帮助信息的函数
	cat << EOF
用法： $0 [-d] [-h] [-f] image_path（需要转换的图片路径） 
  或： $0 image_path [-d] [-h] [-f]
参数： 
  -d  转换后删除原始PNG文件
  -h  显示此帮助信息
  -f  强制转换，跳过图像类型分析
示例： 
  $0 /path/to/image.png      # 仅转换适合的图像
  $0 -d /path/to/image.png   # 转换适合的图像并删除原文件
  $0 /path/to/image.png -d   # 同上，参数位置灵活
  $0 -f /path/to/image.png   # 强制转换，不进行图像类型分析
EOF
}

# 初始化参数
delete_original=false
force_convert=false
image_path=""

# 处理命令行参数，兼容参数在文件路径前后的情况
process_args() {
  for arg in "$@"; do
    if [[ "$arg" == "-d" ]]; then
      delete_original=true
    elif [[ "$arg" == "-f" ]]; then
      force_convert=true
    elif [[ "$arg" == "-h" ]]; then
      USAGE
      exit 0
    elif [[ "$arg" != -* ]]; then
      # 如果不是以-开头，认为是文件路径
      image_path="$arg"
    fi
  done
}

# 处理传入的所有参数
process_args "$@"

# 检查是否提供了图片路径
if [ -z "$image_path" ]; then
  echo "请提供需要转换格式的图片"
  USAGE
  exit 1
fi

# 检查文件是否存在
if [ ! -f "$image_path" ]; then
  echo "错误：文件 '$image_path' 不存在"
  exit 1
fi

# 检测ffmpeg是否安装，没有则提示安装
if ! command -v ffmpeg &> /dev/null; then
  echo "错误：未安装ffmpeg，请先安装"
  echo "安装方法："
  echo "  MacOS: brew install ffmpeg "
  exit 1
fi

# 检测jpegoptim是否安装，没有则提示安装
if ! command -v jpegoptim &> /dev/null; then
  echo "错误：未安装jpegoptim，请先安装"
  echo "安装方法："
  echo "  MacOS: brew install jpegoptim "
  exit 1
fi

# 检测ImageMagick是否安装，用于图像分析
if ! command -v identify &> /dev/null; then
  echo "错误：未安装ImageMagick，请先安装"
  echo "安装方法："
  echo "  MacOS: brew install imagemagick "
  exit 1
fi

# 获取原始PNG文件大小
file_size_png=$(ls -lh "$image_path" | awk '{print $5}')

# 将文件后缀改为jpg
image_path_jpg="${image_path%.png}.jpg"

# 分析图像类型，判断是否适合转换为JPG
if [ "$force_convert" = "false" ]; then
  echo "分析图像类型..."
  
  # 获取图像颜色数量
  colors=$(identify -format "%k" "$image_path")
  
  # 获取图像宽度和高度
  width=$(identify -format "%w" "$image_path")
  height=$(identify -format "%h" "$image_path")
  
  # 检查图像是否有透明通道
  has_alpha=$(identify -format "%A" "$image_path")
  
  # 计算图像大小（像素数）
  image_size=$((width * height))
  
  # 检查是否为简单图形（颜色数量少）
  if [ "$colors" -lt 50 ]; then
    echo "检测到图像颜色数量较少（$colors种颜色），可能是简单图形或图标，不适合转换为JPG。"
    echo "跳过转换。如需强制转换，请使用 -f 参数。"
    exit 0
  fi
  
  # 检查是否有透明通道
  if [ "$has_alpha" = "True" ]; then
    echo "检测到图像包含透明通道，转换为JPG会丢失透明度。"
    echo "跳过转换。如需强制转换，请使用 -f 参数。"
    exit 0
  fi
  
  # 如果图像尺寸较小（例如小于100x100像素），可能是图标
  if [ "$image_size" -lt 10000 ]; then
    echo "检测到图像尺寸较小（${width}x${height}），可能是图标，不适合转换为JPG。"
    echo "跳过转换。如需强制转换，请使用 -f 参数。"
    exit 0
  fi
  
  echo "图像分析完成，适合转换为JPG。"
fi

# 使用ffmpeg将png转jpg
# -q:v 1 设置非常高的 JPEG 质量。质量范围为 1-31，其中 1 表示最高质量/最高比特率，31 表示最低质量
echo "正在转换图像..."
ffmpeg -i "$image_path"  -q:v 3 "$image_path_jpg"

# 使用jpegoptim优化jpg文件
# --strip-all: 移除所有EXIF元数据以减少文件大小
# --preserve: 保留图像质量，不进行有损压缩
# --all-progressive: 使图像为渐进式加载，提高web显示体验
# 经测试，多数情况，上面参数转jpg后， 再次压缩反而会变大

#echo "正在优化JPG..."
#jpegoptim --strip-all --preserve --all-progressive "$image_path_jpg" 例如
#assets/fizzly/character30.jpg 1125x1233 24bit N COM [OK] 119972 --> 123018 bytes (-2.54%), skipped.

# 获取转换后JPG文件大小
file_size_jpg=$(ls -lh "$image_path_jpg" | awk '{print $5}')

# 比较转换前后的文件大小
echo "转换完成:"
echo "原始文件: $image_path ($file_size_png)"
echo "转换文件: $image_path_jpg ($file_size_jpg)"

# 检查转换后的文件是否变大
png_size_bytes=$(ls -l "$image_path" | awk '{print $5}')
jpg_size_bytes=$(ls -l "$image_path_jpg" | awk '{print $5}')

if [ "$jpg_size_bytes" -gt "$png_size_bytes" ]; then
  echo "警告: 转换后的JPG文件比原PNG文件大 $(( (jpg_size_bytes - png_size_bytes) * 100 / png_size_bytes ))%"
  echo "建议保留原PNG文件，因为它更小。"
  
  # 如果JPG比PNG大，且没有设置强制删除原文件，则删除JPG
  if [ "$delete_original" = "false" ]; then
    echo "自动删除较大的JPG文件..."
    rm "$image_path_jpg"
    echo "已保留原始PNG文件。"
    exit 0
  fi
fi

# 如果带-d参数，删除原来图片
if [ "$delete_original" = "true" ]; then
  echo "删除原始PNG文件..."
  rm "$image_path"
fi