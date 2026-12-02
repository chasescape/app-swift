# 应该跟flutter的依赖项目
export product_name="temp_a_2"
export product_machine_flag_file=~/.qisi1v1/product_machine

# 控制是否开启firebase
export activate_firebase="false"
export google_sevices_config_target="./android/app/google-services.json"
export google_sevices_config_templ=""


function initBuild() {
  if [ ! -f "${product_machine_flag_file}" ];then
    #  非打包机需要提醒commit操作
    # 检查git状态是否干净
    if [ -z "$(git status --porcelain)" ]; then
      echo "Git状态干净,继续打包流程"
    else
      echo "打包最后执行git reset --hard命令,这将会删除所有修改,请确保修改内容都已commit"
      read -p "是否继续执行 (y/n) " yn

      case $yn in
        [yY] ) echo '继续打包流程';;
      	* )
      		exit 1;;
      esac
    fi

  else
    # 生产环境 打包前确保项目干净
    git add -A .
    git reset --hard
  fi
}


function beforeBuild() {
  # 开启异常中断打包流程
  set -e

  # 图片混淆
#  dart run scripts/image_confuse/image_confuse.dart encode

  # 混淆资源
  dart run ./scripts/assets.dart confuseAssets
  # 更新pubspec.yaml
  dart run tools/util/p_asset.dart

  # api混淆
  dart run ./scripts/api_confuse/confuse.dart encode

  # 字符串加解密
#  dart run ./scripts/string_confuse/string_confuse.dart encode

  set +e
}

function afterBuild() {
  # 还原打包流程处理的事情
  git add -A .
  git reset --hard
  date
}