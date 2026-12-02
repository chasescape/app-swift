#!/bin/bash

# =====================================================
# 脚本名称: resource_processor.sh
# 脚本功能: A面资源处理自动化脚本
# 基于: a_resource_prompt.txt 的规则转换而来
# 功能描述:
#   1. 文件单一化处理(从3.0x覆盖移动到A面，删除2.0x和3.0x中的文件)
#   2. 数字序列文件处理
#   3. PNG转JPG格式转换
#   4. 文件大小检测和单一化
#   5. 图片压缩优化
# =====================================================

# 显示帮助信息
USAGE() {
    cat << EOF
用法: $0 [-d <A面资源目录>] [-r <数字范围开始>-<数字范围结束>] [-h]

参数说明:
  -d <目录>    指定A面资源目录的路径 (可选，默认: assets/项目名)
  -r <范围>    指定数字文件名范围，格式: 开始-结束 (默认: 1-30)
  -h           显示此帮助信息

示例:
  $0                                    # 使用默认目录 assets/项目名
  $0 -r 1-50                           # 使用默认目录，自定义数字范围
  $0 -d /path/to/assets/bimg           # 指定目录
  $0 -d /path/to/assets/mello -r 10-25 # 指定目录和数字范围

功能说明:
本脚本会按顺序执行以下操作:
1. 对包含指定数字范围的文件进行单一化处理
2. 将符合条件的文件转换为JPG格式
3. 获取3.0x目录中文件的大小信息
4. 对大于600KB的文件进行单一化处理
5. 对处理后的文件进行压缩优化

文件单一化定义:
- 将3.0x目录中的文件覆盖移动到A面资源目录
- 删除2.0x和3.0x目录中的对应文件
EOF
}

# 初始化变量

start_num="1"
end_num="30"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 获取项目根目录和项目名
project_root="$(cd "$script_dir/../.." && pwd)"
project_name="$(basename "$project_root" | tr '[:upper:]' '[:lower:]')"
default_resource_dir="$project_root/assets/$project_name"

resource_dir=$default_resource_dir

# 解析命令行参数
while getopts "d:r:h" opt; do
    case $opt in
        d)
            resource_dir="$OPTARG"
            ;;
        r)
            if [[ "$OPTARG" =~ ^([0-9]+)-([0-9]+)$ ]]; then
                start_num="${BASH_REMATCH[1]}"
                end_num="${BASH_REMATCH[2]}"
            else
                echo "错误: 数字范围格式不正确，应为: 开始-结束 (如: 1-30)"
                exit 1
            fi
            ;;
        h)
            USAGE
            exit 0
            ;;
        \?)
            echo "错误: 无效的选项 -$OPTARG"
            USAGE
            exit 1
            ;;
    esac
done

# 检查目录是否存在
if [ ! -d "$resource_dir" ]; then
    echo "错误: 目录 '$resource_dir' 不存在"
    exit 1
fi

# 转换为绝对路径
resource_dir="$(cd "$resource_dir" && pwd)"

# 检查必需的子目录
twox_dir="$resource_dir/2.0x"
threex_dir="$resource_dir/3.0x"

if [ ! -d "$twox_dir" ]; then
    echo "警告: 2.0x目录不存在: $twox_dir"
fi

if [ ! -d "$threex_dir" ]; then
    echo "警告: 3.0x目录不存在: $threex_dir"
fi

# 检查必需的工具脚本
png2jpg_script="$script_dir/png2jpg.sh"
image_info_script="$script_dir/image_info.sh"
zip_image_script="$script_dir/zip_image.sh"

for script in "$png2jpg_script" "$image_info_script" "$zip_image_script"; do
    if [ ! -x "$script" ]; then
        echo "错误: 找不到可执行脚本: $script"
        exit 1
    fi
done

echo "=== 资源处理开始 ==="
echo "A面资源目录: $resource_dir"
echo "数字范围: $start_num-$end_num"
echo ""

# 文件单一化处理函数
# 参数: $1 = 文件名(不含路径)
file_unification() {
    local filename="$1"
    local base_file="$resource_dir/$filename"
    local twox_file="$twox_dir/$filename"
    local threex_file="$threex_dir/$filename"
    
    echo "  处理文件: $filename"
    
    # 如果3.0x目录中存在文件，将其移动到A面资源目录
    if [ -f "$threex_file" ]; then
        echo "    从3.0x目录覆盖移动到A面资源目录"
        cp "$threex_file" "$base_file"
        rm "$threex_file"
    fi
    
    # 删除2.0x目录中的文件(如果存在)
    if [ -f "$twox_file" ]; then
        echo "    删除2.0x目录中的文件"
        rm "$twox_file"
    fi
    
    # 删除3.0x目录中的文件(如果仍然存在)
    if [ -f "$threex_file" ]; then
        echo "    删除3.0x目录中的文件"
        rm "$threex_file"
    fi
}

# 步骤1: 对包含指定数字范围的文件进行单一化处理
echo "步骤1: 处理包含数字${start_num}到${end_num}的文件..."

# 生成数字序列
for ((i=10#$start_num; i<=10#$end_num; i++)); do
    # 使用原始数字，不补0
    num=$i
    
    # 查找包含该数字的文件
    find "$resource_dir" -maxdepth 1 -name "*${num}*" -type f | while read -r file; do
        filename=$(basename "$file")
        echo "发现数字文件: $filename"
        file_unification "$filename"
    done
    
    # 同时检查子目录中的文件
    for subdir in "$twox_dir" "$threex_dir"; do
        if [ -d "$subdir" ]; then
            find "$subdir" -maxdepth 1 -name "*${num}*" -type f | while read -r file; do
                filename=$(basename "$file")
                echo "发现数字文件: $filename (在$(basename "$subdir")目录)"
                file_unification "$filename"
            done
        fi
    done
done

echo "步骤1完成"
echo ""

# 步骤2: 对符合规则1的文件使用png2jpg.sh转为jpg
echo "步骤2: 转换PNG文件为JPG格式..."

# 先收集所有需要转换的PNG文件到数组
declare -a png_files_array
for ((i=10#$start_num; i<=10#$end_num; i++)); do
    num=$i
    
    # 查找包含该数字的PNG文件并添加到数组
    while IFS= read -r -d '' png_file; do
        png_files_array+=("$png_file")
#        echo "发现PNG文件: $png_file"
    done < <(find "$resource_dir" -maxdepth 1 -name "*${num}*.png" -type f -print0)
done



# 处理数组中的PNG文件
for png_file in "${png_files_array[@]}"; do
    echo "转换PNG文件: $(basename "$png_file") (路径: $png_file)"
    "$png2jpg_script" -d "$png_file"
done

echo "总共发现 ${#png_files_array[@]} 个PNG文件需要转换"
echo "步骤2完成"
echo ""


# 步骤3: 获取3.0x目录文件大小信息
echo "步骤3: 获取3.0x目录文件大小信息..."

declare -a large_files
if [ -d "$threex_dir" ]; then
    find "$threex_dir" -type f | while read -r file; do
        # 使用image_info.sh获取文件大小信息
        size_info=$("$image_info_script" "$file" 2>/dev/null)
        if [ $? -eq 0 ]; then
            echo "$size_info"
            
            # 提取文件大小(字节)
            file_size_bytes=$(echo "$size_info" | awk '{print $NF}')
            
            # 检查是否大于400KB (400 * 1024 = 409600 bytes)
            if [ "$file_size_bytes" -gt 409600 ]; then
                filename=$(basename "$file")
                echo "  大文件发现: $filename (${file_size_bytes}字节)"
                echo "$filename" >> /tmp/large_files_list.txt
            fi
        fi
    done
else
    echo "3.0x目录不存在，跳过此步骤"
fi

echo "步骤3完成"
echo ""

# 步骤4: 对大于400KB的文件进行单一化处理
echo "步骤4: 处理大于400KB的文件..."

if [ -f /tmp/large_files_list.txt ]; then
    while IFS= read -r filename; do
        echo "处理大文件: $filename"
        file_unification "$filename"
    done < /tmp/large_files_list.txt
    rm -f /tmp/large_files_list.txt
else
    echo "没有发现大于400KB的文件"
fi

echo "步骤4完成"
echo ""

# 步骤5: 对处理的文件进行压缩
echo "步骤5: 压缩处理后的文件..."

# 压缩所有在A面资源目录中的图片文件
find "$resource_dir" -maxdepth 1 -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" \) | while read -r image_file; do
    echo "压缩文件: $(basename "$image_file")"
    "$zip_image_script" "$image_file"
done

echo "步骤5完成"
echo ""

echo "=== 资源处理完成 ==="
echo "处理目录: $resource_dir"
echo "数字范围: $start_num-$end_num"
echo ""
echo "所有步骤已完成！"
