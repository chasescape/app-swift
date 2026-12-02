#!/bin/bash

USAGE() {
	#显示帮助信息的函数
	cat << EOF
用法： $0 api_hash.txt (api混淆文件)
EOF
}


# 检查参数是否为空
if [ -z "$1" ]; then
  echo "请提供数据文件名作为参数"
  USAGE
  exit 1
fi

# 读取文件内容
file="$1"
data=$(cat $file)

# 将数据转换为Flutter的Map类型
map="{\n"
while IFS= read -r line; do
  key=$(echo $line | cut -d' ' -f1)
  value=$(echo $line | cut -d' ' -f3 | tr -d '\r')
  map+="    \"$value\": \"$key\",\n"
done <<< "$data"
map+="}"

## 生成.dart文件
output_file="scripts/api_confuse/api_map.dart"
echo -e "final Map<String, String> apiMap = $map;" > $output_file
#awk 'BEGIN {printf "const apiMap = \{\n";}{printf "  \47%s\47: \47%s\47,\n", $3, $1;}END{printf "\};\n";}' $file > $output_file

echo "转换完成，生成的内容已保存到 $output_file 文件中"
