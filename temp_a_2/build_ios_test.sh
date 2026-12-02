#!/bin/bash

. ./build_util.sh
app_bundle_id=net.funny.temp.preview
initBuild
if [ -z "${product_name}" ]; then
 echo "项目名称product_name不能为空！"
 exit 1
fi

if [ -z "${app_bundle_id}" ]; then
 echo "包名app_bundle_id不能为空！"
 exit 2
fi

root_config_dir=~/.qisi1v1


product_machine_flag_file="${root_config_dir}/product_machine"
if [ -f "${product_machine_flag_file}" ];then
  echo "打包机不能执行测试环境打包！ 若确定不是打包机，请删除该文件：${product_machine_flag_file}"
  exit 4
fi


beforeBuild

# 从xcode项目生成ExportDevelopment.plist 文件
dart run tools/generate_export_plist.dart

flutter build ipa \
--release \
--target=lib/main_dev.dart \
--flavor=TestEnv \
--obfuscate \
--split-debug-info=./flutter_symbols \
--dart-define=APP_BUNDLE_ID="${app_bundle_id}" \
--export-options-plist="./ExportDevelopment.plist"

afterBuild


echo ""
echo "================================"
echo "开始上传 IPA 到AppHost..."
echo "================================"
./tools/upload.sh
if [ $? -eq 0 ]; then
  echo "\033[32m✓ IPA 上传成功\033[0m"
else
  echo "\033[31m✗ IPA 上传失败\033[0m"
  exit 5
fi