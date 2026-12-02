. ./build_util.sh
app_bundle_id=net.funny.temp.product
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
#proj_config_dir="${root_config_dir}/${product_name}"
if [ ! -d "${root_config_dir}" ];then
  echo "文件夹不存在！ ${root_config_dir}"
  exit 3
fi

product_machine_flag_file="${root_config_dir}/product_machine"
if [ ! -f "${product_machine_flag_file}" ];then
  echo "非打包机不能执行生产环境打包！ 请在打包机生成该文件：${product_machine_flag_file}"
  exit 4
fi


beforeBuild

#从xcode项目生成ExportDistribution.plist 文件
dart run tools/generate_export_plist.dart -p

flutter build ipa \
--release \
--target=lib/main_prod.dart \
--flavor=ProductEnv \
--obfuscate \
--split-debug-info=./flutter_symbols \
--dart-define=APP_BUNDLE_ID="${app_bundle_id}" \
--export-options-plist="./ExportDistribution.plist"

afterBuild

open build/ios/ipa