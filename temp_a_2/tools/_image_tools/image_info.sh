#!/bin/bash

# =====================================================
# 脚本名称: image_info.sh
# 脚本功能: 获取图片文件的大小信息
# 使用方法: ./image_info.sh <图片路径>
# 参数说明:
#    <图片路径> - 要查询的图片文件的路径
# 输出内容:
#    图片路径、人类可读格式的大小(KB/MB)、以字节为单位的大小
# 使用示例:
#    ./image_info.sh ./assets/images/logo.png
# =====================================================

# 定义用法说明函数
USAGE() {
	#显示帮助信息的函数
	cat << EOF
用法： $0 <图片路径>
功能： 获取指定图片文件的大小信息
示例： $0 ./assets/images/logo.png
EOF
}


# 检查参数是否为空，如果为空则显示错误信息并退出
if [ -z "$1" ]; then
  echo "请提供图片文件路径作为参数"
  USAGE
  exit 1
fi


# 将第一个命令行参数保存为图片路径
image_path="$1"
# 获取文件的大小（人类可读格式，如KB、MB等）
file_size=$(ls -hl "$image_path" | awk '{print $5}')
# 获取文件的大小（以字节为单位的数值）
file_size_num=$(ls -l "$image_path" | awk '{print $5}')

# 输出图片信息：路径、人类可读大小和字节大小
echo "图片大小: $image_path $file_size $file_size_num "
