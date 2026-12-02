#!/bin/bash

# 对info.plist的FLTEnableImpeller项的值进行true或者false的切换

# 脚本使用方法：
# ./tools/impeller_toggle.sh


######  配置
info_plist_path=./ios/Runner/Info.plist
######




# 检查文件是否存在
if [ ! -f "$info_plist_path" ]; then
    echo "错误: Info.plist 文件不存在: $info_plist_path"
    exit 1
fi

# 查找 FLTEnableImpeller 后的值并进行切换
#value_line=$(grep -n "FLTEnableImpeller" "$info_plist_path")
#current_value=$(echo "$value_line" | grep -o "true")
#if [ "$current_value" != "true" ]; then
#  current_value=$(echo "$value_line" | grep -o "false")
#fi

# 使用 awk 查找 FLTEnableImpeller 键后的行并切换布尔值
awk '
/<key>FLTEnableImpeller<\/key>/ {
    print $0
    getline
    if ($0 ~ /true/) {
        gsub(/true/, "false")
        print $0
    } else if ($0 ~ /false/) {
        gsub(/false/, "true")
        print $0
    } else {
        print $0
    }
    next
}
{ print }
' "$info_plist_path" > "$info_plist_path.tmp" && mv "$info_plist_path.tmp" "$info_plist_path"

# 查看修改结果
echo "修改后结果:"
grep -n "FLTEnableImpeller" -A 1 "$info_plist_path"