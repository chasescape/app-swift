#!/bin/bash
# 启动页处理
# 将启动页改为jpg图片


script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
png2jpg_script="$script_dir/png2jpg.sh"

# 资源目录
project_root="$(cd "$script_dir/../.." && pwd)"
project_name="$(basename "$project_root" | tr '[:upper:]' '[:lower:]')"
default_resource_dir="$project_root/assets/$project_name"
resource_dir=$default_resource_dir

# 默认搜索 resource_dir目录下 背景图片
# png jpg 大小大于90Kb  launch splash spash boot loading screen
# 寻找png文件


# 替换Xcode工程启动页函数
# 参数: $1 = 新启动图片的路径
update_launch_image() {
    local new_launch_image="$1"

    # 检查参数是否提供
    if [ -z "$new_launch_image" ]; then
        echo "错误: 请提供启动图片路径作为参数"
        echo "用法: update_launch_image <图片路径>"
        return 1
    fi

    # 检查文件是否存在
    if [ ! -f "$new_launch_image" ]; then
        echo "错误: 文件 '$new_launch_image' 不存在"
        return 1
    fi

    local cur_dir=$(pwd)
    local launch_image_dir="$cur_dir/ios/Runner/Assets.xcassets/LaunchImage.imageset"

    # 检查启动图目录是否存在
    if [ ! -d "$launch_image_dir" ]; then
        echo "错误: 启动图目录不存在: $launch_image_dir"
        return 1
    fi

    echo "开始更新启动图: $new_launch_image"

    # 1. 删除旧的图片文件
    echo "  删除旧的图片文件..."
    cd "$launch_image_dir"
    rm -f *.jpg *.png

    # 2. 拷贝新图片到启动图目录
    echo "  复制新图片到启动图目录..."
    cd "$cur_dir"
    cp "$new_launch_image" "$launch_image_dir/"

    # 3. 删除Contents.json中的filename字段
    echo "  更新Contents.json配置..."
    sed -i '' 's/"filename" : ".*",//g' "$launch_image_dir/Contents.json"

    # 4. 为3x添加新的filename字段
    local new_launch_image_name=$(basename "$new_launch_image")
    sed -i '' 's/"scale" : "3x"/"filename" : "'"$new_launch_image_name"'",\n      &/' "$launch_image_dir/Contents.json"

    echo "启动图更新完成: $new_launch_image_name"
    return 0
}


declare -a png_files_array
# 查找包含该数字的PNG文件并添加到数组
while IFS= read -r -d '' file_item; do
  # 寻找 launch splash spash boot loading screen 字样
  if [[ "$file_item" == *"launch"*
  || "$file_item" == *"splash"*
  || "$file_item" == *"spash"*
  || "$file_item" == *"boot"*
  || "$file_item" == *"loading"*
  || "$file_item" == *"start_up"*
  || "$file_item" == *"spark_bg"*
  || "$file_item" == *"screen"* ]]; then
      png_files_array+=("$file_item")
      echo "发现疑似启动页文件: $file_item"
    fi
done < <(find "$resource_dir" -maxdepth 1 \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" \) -type f -size +90k -print0)


# 将png文件转换为jpg文件
for png_file in "${png_files_array[@]}"; do
  echo "转换PNG文件: $(basename "$png_file") (路径: $png_file)"
  # 如果是png转jpg
  if [ "${png_file##*.}" = "png" ]; then
    "$png2jpg_script" -d "$png_file"
  fi

  # 将png_file的.png后缀转为jpg
  new_launch_image=$(echo "$png_file" | sed 's/\.png$/\.jpg/' )
  update_launch_image "$new_launch_image"
done


