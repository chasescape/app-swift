

# 【配置钉钉机器人通知】(可选)  

# iOS清理&天气 测试反馈
__DINGTALK_WEBHOOK_URL="https://oapi.dingtalk.com/robot/send?access_token=d0b87a32b8e8afe4bfc72db40ed56b3246abf0472bb852e01c07f4123760cdd2"

# iOS清理&天气 ios测试反馈
# __DINGTALK_WEBHOOK_URL="https://oapi.dingtalk.com/robot/send?access_token=39316f5b9931f6db5171dc3bad67b067efea34a3ee91d8bcb259ce8c799ee4a2"


__WORKSPACE_FILE=$(find . -name "*.xcworkspace" -maxdepth 1 | head -1)
if [[ -z "$__WORKSPACE_FILE" ]]; then
  # 如果当前目录没找到，查找父目录
  __WORKSPACE_FILE=$(find .. -name "*.xcworkspace" -maxdepth 1 | head -1)
fi

if [[ -n "$__WORKSPACE_FILE" ]]; then
  __SCHEME_NAME=$(basename "$__WORKSPACE_FILE" .xcworkspace)
  echo "自动检测到项目名称: $__SCHEME_NAME (文件位置: $__WORKSPACE_FILE)"
else
  # 如果没有找到.xcworkspace文件，使用默认值
  __SCHEME_NAME="error"
  echo "未找到.xcworkspace文件"
  exit 0
fi

# 读取项目的DEVELOPMENT_TEAM值
__PROJECT_FILE=""
if [[ -n "$__WORKSPACE_FILE" ]]; then
  # 根据workspace文件位置确定project.pbxproj路径
  __PROJECT_ROOT_PATH="${__WORKSPACE_FILE%/*}"
  __PROJECT_FILE="${__PROJECT_ROOT_PATH}/${__SCHEME_NAME}.xcodeproj/project.pbxproj"
fi

if [[ -f "$__PROJECT_FILE" ]]; then
  __DEVELOPMENT_TEAM=$(grep -m1 "DEVELOPMENT_TEAM" "$__PROJECT_FILE" | awk -F '=' '{print $2}' | awk -F ';' '{print $1}' | sed 's/[[:space:]]//g')
  if [[ -n "$__DEVELOPMENT_TEAM" ]]; then
    echo "自动检测到DEVELOPMENT_TEAM: $__DEVELOPMENT_TEAM"
  else
    __DEVELOPMENT_TEAM="--"
    echo "未找到DEVELOPMENT_TEAM，使用默认值: $__DEVELOPMENT_TEAM"
  fi
else
  __DEVELOPMENT_TEAM="--"
  echo "未找到项目文件，使用默认DEVELOPMENT_TEAM: $__DEVELOPMENT_TEAM"
fi

# 更新ExportOptions.plist中的teamID
__PLIST_FILE="./Plist/ExportOptions.plist"
if [[ -f "$__PLIST_FILE" && "$__DEVELOPMENT_TEAM" != "--" ]]; then
  /usr/libexec/PlistBuddy -c "Set :teamID $__DEVELOPMENT_TEAM" "$__PLIST_FILE" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :teamID string $__DEVELOPMENT_TEAM" "$__PLIST_FILE"
  echo "已更新 $__PLIST_FILE 中的teamID为: $__DEVELOPMENT_TEAM"
else
  echo "跳过更新plist文件，DEVELOPMENT_TEAM为默认值或文件不存在"
fi


# 把__DEVELOPMENT_TEAM的值 放置到当前文件目录下的Plist中的 plist文件中的teamID的值进行更换
__PLIST_FILE="./Plist/ExportOptions.plist"

# 更新ExportOptions.plist中的teamID
if [[ -f "$__PLIST_FILE" && "$__DEVELOPMENT_TEAM" != "--" ]]; then
  # 使用sed命令替换plist文件中teamID对应的string值
  sed -i '' "s/<string>xxx1<\/string>/<string>$__DEVELOPMENT_TEAM<\/string>/" "$__PLIST_FILE"
  echo "已更新 $__PLIST_FILE 中的teamID为: $__DEVELOPMENT_TEAM"
else
  echo "跳过更新plist文件，DEVELOPMENT_TEAM为默认值或文件不存在"
  exit 0

fi


# SIGN_DEVELOPMENT
__CODE_SIGN_DEVELOPMENT="iPhone Developer: yingxia zhao (S57U2B425Z)"
# BUILD_CONFIGURATION
__BUILD_CONFIGURATION="Release"



# 【配置上传到蒲公英相关信息】(可选)
__PGYER_U_KEY="295ed9b392d1a6dd576a5a0574e76f48"
__PGYER_API_KEY="dd7735483778b03e4ea7e53b6016b37a"

# 【配置上传到 Fir】(可选)
__FIR_API_TOKEN="xxxx"



# 【配置证书】(如果只有一个证书时该项 可选)
#__CODE_SIGN_DISTRIBUTION="iPhone Distribution: xxxxxxxxxxxCo., Ltd."
#__CODE_SIGN_DEVELOPMENT="iPhone Developer: xxxx xxxx (5xxxxxxxxxx2V)"

#__CODE_SIGN_DEVELOPMENT="iPhone Developer: yingxia zhao (S57U2B425Z)"
#__CODE_SIGN_DEVELOPMENT="Apple Development: haimin wu (RQN8ANSGP5)"



# 发布APP Store 账号密码
#__IOS_SUBMIT_ACCOUNT="apple id"
#__IOS_SUBMIT_PASSWORD="xxxxxx"


# ==================== 公共部分 =====================
# ######### 脚本样式 #############
__TITLE_LEFT_COLOR="\033[36;1m==== "
__TITLE_RIGHT_COLOR=" ====\033[0m"

__OPTION_LEFT_COLOR="\033[33;1m"
__OPTION_RIGHT_COLOR="\033[0m"

__LINE_BREAK_LEFT="\033[32;1m"
__LINE_BREAK_RIGHT="\033[0m"

# 红底白字
__ERROR_MESSAGE_LEFT="\033[41m ! ! ! "
__ERROR_MESSAGE_RIGHT=" ! ! ! \033[0m"

# xcode version
XCODE_BUILD_VERSION=$(xcodebuild -version)
echo "-------------- Xcode版本: $XCODE_BUILD_VERSION -------------------"

# 等待用户输入时间
__WAIT_ELECT_TIME=0.2

# 选择项输入方法 接收3个参数：1、选项标题 2、选项数组 3、选项数组的长度(0~256)
function READ_USER_INPUT() {
  title=$1
  options=$2
  maxValue=$3
  echo "${__TITLE_LEFT_COLOR}${title}${__TITLE_RIGHT_COLOR}"
  for option in ${options[*]}; do
    echo "${__OPTION_LEFT_COLOR}${option}${__OPTION_RIGHT_COLOR}"
  done
  read
  __INPUT=$REPLY
  expr $__INPUT "+" 10 &> /dev/null
  if [[ $? -eq 0 ]]; then
    if [[ $__INPUT -gt 0 && $__INPUT -le $maxValue ]]; then
      return $__INPUT
    else
      echo "${__ERROR_MESSAGE_LEFT}输入越界了，请重新输入${__ERROR_MESSAGE_RIGHT}"
      READ_USER_INPUT $title "${options[*]}" $maxValue
    fi
  else
    echo "${__ERROR_MESSAGE_LEFT}输入有误，请输入0~256之间的数字序号${__ERROR_MESSAGE_RIGHT}"
    READ_USER_INPUT $title "${options[*]}" $maxValue
  fi
}

# 打印信息
function printMessage() {
  pMessage=$1
  echo "${__LINE_BREAK_LEFT}${pMessage}${__LINE_BREAK_RIGHT}"
}

# 1. 请选择 SCHEME
#__SELECT_TARGET_OPTIONS=("1.AutoPackingDemo")
#READ_USER_INPUT "请选择对应的Target: " "${__SELECT_TARGET_OPTIONS[*]}" ${#__SELECT_TARGET_OPTIONS[*]}
#
#__SELECT_TARGET_OPTION=$?
#if [[ $__SELECT_TARGET_OPTION -eq 1 ]]; then
#  __BUILD_TARGET="AutoPackingDemo"
#  __SCHEME_NAME="AutoPackingDemo"
#else
#  printMessage "这里请填写好你工程的所有target, 如果只有一个建议写死如下"
#  # __BUILD_TARGET="AutoPackingDemo"
#  exit 1
#fi
#__SCHEME_NAME="IdiomRelay"

# 2.Debug 或者 Release 选项
#__PACK_ENV_OPTIONS=("1.Release" "2.Debug")
#READ_USER_INPUT "请选择打包类型: " "${__PACK_ENV_OPTIONS[*]}" ${#__PACK_ENV_OPTIONS[*]}
#
#__PACK_ENV_OPTION=$?
#if [[ $__PACK_ENV_OPTION -eq 1 ]]; then
#  __BUILD_CONFIGURATION="Release"
#elif [[ $__PACK_ENV_OPTION -eq 2 ]]; then
#  __BUILD_CONFIGURATION="Debug"
#fi

# current model
#__BUILD_CONFIGURATION="Debug"
#__BUILD_CONFIGURATION="Debug"

# 3. 工程类型(.xcworkspace项目,赋值true; .xcodeproj项目, 赋值false)
__IS_WORKSPACE_OPTIONS=("1.是" "2.否")
#READ_USER_INPUT "请选择是否是.xcworkspace项目: " "${__IS_WORKSPACE_OPTIONS[*]}" ${#__IS_WORKSPACE_OPTIONS[*]}
#__IS_WORKSPACE_OPTION=$?
__IS_WORKSPACE_OPTION=1

# 4.# AdHoc, AppStore, Enterprise, Development
#__PACK_TYPES=("1.AdHoc" "2.AppStore" "3.Enterprise" "4.Development")
#READ_USER_INPUT "请选择打包环境类型(输入序号，直接回车): " "${__PACK_TYPES[*]}" ${#__PACK_TYPES[*]}
#__PACK_TYPE=$?
#if [[ $__PACK_TYPE -eq 1 ]]; then
#  __EXPORT_OPTIONS_PLIST_PATH="./AutoPacking/Plist/AdHocExportOptionsPlist.plist"
#  __BUILD_METHOD_NAME="AdHoc"
#elif [[ $__PACK_TYPE -eq 2 ]]; then
#  __EXPORT_OPTIONS_PLIST_PATH="./AutoPacking/Plist/AppStoreExportOptionsPlist.plist"
#  __BUILD_METHOD_NAME="AppStore"
#elif [[ $__PACK_TYPE -eq 3 ]]; then
#  __EXPORT_OPTIONS_PLIST_PATH="./AutoPacking/Plist/EnterpriseExportOptionsPlist.plist"
#  __BUILD_METHOD_NAME="Enterprise"
#elif [[ $__PACK_TYPE -eq 4 ]]; then
#  __EXPORT_OPTIONS_PLIST_PATH="./AutoPacking/Plist/DevelopmentExportOptionsPlist.plist"
#  __BUILD_METHOD_NAME="Development"
#fi
__EXPORT_OPTIONS_PLIST_PATH="./AutoPacking/Plist/ExportOptions.plist"
__BUILD_METHOD_NAME="Development"

# 5.上传安装包到指定位置
__UPLOAD_IPA_OPTIONS=("1.None" "2.Pgyer" "3.Fir" "4.Pgyer")
#READ_USER_INPUT "请选择ipa上传位置: " "${__UPLOAD_IPA_OPTIONS[*]}" ${#__UPLOAD_IPA_OPTIONS[*]}
#__UPLOAD_IPA_OPTION=$?
__UPLOAD_IPA_OPTION=2

# 6. 成功出包后是否自动打开文件夹
__IS_AUTO_OPENT_FILE_OPTIONS=("1.是" "2.否")
#READ_USER_INPUT "是否自动打开文件夹: " "${__IS_AUTO_OPENT_FILE_OPTIONS[*]}" ${#__IS_AUTO_OPENT_FILE_OPTIONS[*]}
#__IS_AUTO_OPENT_FILE_OPTION=$?
__IS_AUTO_OPENT_FILE_OPTION=2

# 7. 是否立即开始打包
__IS_NOW_STAR_PACKINGS=("1.是" "2.否")
#READ_USER_INPUT "是否立即开始打包: " "${__IS_NOW_STAR_PACKINGS[*]}" ${#__IS_NOW_STAR_PACKINGS[*]}
#__IS_NOW_STAR_PACKING=$?
__IS_NOW_STAR_PACKING=1

if [[ $__IS_NOW_STAR_PACKING -eq 1 ]]; then
  printMessage "已开始打包"
elif [[ $__IS_NOW_STAR_PACKING -eq 2 ]]; then
  printMessage "您退出了自动打包脚本"
  exit 1
fi

# ===============================自动打包部分=============================
# 打包计时
__CONSUME_TIME=0
# 回退到工程目录
cd ../
__PROGECT_PATH=`pwd`

# 获取项目名称
__PROJECT_NAME=`find . -name *.xcodeproj | awk -F "[/.]" '{print $(NF-1)}'`

# 已经指定Target的Info.plist文件路径 【配置Info.plist的名称】
__CURRENT_INFO_PLIST_NAME="Info.plist"
# 获取 Info.plist 路径  【配置Info.plist的路径】
__CURRENT_INFO_PLIST_PATH="${__PROJECT_NAME}/${__CURRENT_INFO_PLIST_NAME}"
\

# ✅：确保此路径正确 printMessage "info 路径 = ${__CURRENT_INFO_PLIST_PATH}"

# 获取版本号
__BUNDLE_VERSION=`/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" ${__CURRENT_INFO_PLIST_PATH}`
# 获取编译版本号
__BUNDLE_BUILD_VERSION=`/usr/libexec/PlistBuddy -c "Print CFBundleVersion" ${__CURRENT_INFO_PLIST_PATH}`

# Xcode11 以上版本
if [[ $XCODE_BUILD_VERSION =~ "Xcode 11" || $XCODE_BUILD_VERSION =~ "Xcode11" ]]; then
  __BUNDLE_VERSION_TAG="MARKETING_VERSION"
  __BUNDLE_BUILD_VERSION_TAG="CURRENT_PROJECT_VERSION"
  __PROJECT_ROOT_PATH=`find . -name *.xcodeproj`
  __PBXPROJ_PATH="$__PROJECT_ROOT_PATH/project.pbxproj"
  __BUNDLE_VERSION_11=$(grep "${__BUNDLE_VERSION_TAG}" $__PBXPROJ_PATH | head -1 | awk -F '=' '{print $2}' | awk -F ';' '{print $1}' | sed s/[[:space:]]//g)
  __BUNDLE_BUILD_VERSION_11=$(grep "${__BUNDLE_BUILD_VERSION_TAG}" $__PBXPROJ_PATH | head -1 | awk -F '=' '{print $2}' | awk -F ';' '{print $1}' | sed s/[[:space:]]//g)

  if [[ -n "$__BUNDLE_VERSION_11" ]]; then
    __BUNDLE_VERSION="$__BUNDLE_VERSION_11";
  fi

  if [[ -n "$__BUNDLE_BUILD_VERSION_11" ]]; then
    __BUNDLE_BUILD_VERSION="$__BUNDLE_BUILD_VERSION_11";
  fi
fi

# 编译生成文件目录
__EXPORT_PATH="./build"

# 指定输出文件目录不存在则创建
if test -d "${__EXPORT_PATH}" ; then
rm -rf ${__EXPORT_PATH}
else
mkdir -pv ${__EXPORT_PATH}
fi

# 归档文件路径
__EXPORT_ARCHIVE_PATH="${__EXPORT_PATH}/${__SCHEME_NAME}.xcarchive"
# ipa 导出路径
__EXPORT_IPA_PATH="${__EXPORT_PATH}"
# 获取时间 如:201706011145
__CURRENT_DATE="$(date +%Y%m%d_%H%M%S)"
# ipa 名字
__IPA_NAME="${__SCHEME_NAME}_V${__BUNDLE_BUILD_VERSION}_${__CURRENT_DATE}"

function print_packing_message() {

  printMessage "打包类型 = ${__BUILD_CONFIGURATION}"
  printMessage "打包导出Plist路径 = ${__EXPORT_OPTIONS_PLIST_PATH}"
  printMessage "工程目录 = ${__PROGECT_PATH}"
  printMessage "当前Info.plist路径 = ${__CURRENT_INFO_PLIST_PATH}"
}

print_packing_message

if [[ $__IS_WORKSPACE_OPTION -eq 1 ]]; then
  # pod install --verbose --no-repo-update

  if [[ ${__BUILD_CONFIGURATION} == "Debug" ]]; then
    # step 1. Clean
    xcodebuild clean  -workspace ${__PROJECT_NAME}.xcworkspace \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION}

    # step 2. Archive
    xcodebuild archive  -workspace ${__PROJECT_NAME}.xcworkspace \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION} \
    -archivePath ${__EXPORT_ARCHIVE_PATH} \
    CFBundleVersion=${__BUNDLE_BUILD_VERSION} \
    -destination generic/platform=ios \
    #CODE_SIGN_IDENTITY="${__CODE_SIGN_DEVELOPMENT}"

  elif [[ ${__BUILD_CONFIGURATION} == "Release" ]]; then
    # step 1. Clean
    xcodebuild clean  -workspace ${__PROJECT_NAME}.xcworkspace \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION}

    # step 2. Archive
    xcodebuild archive  -workspace ${__PROJECT_NAME}.xcworkspace \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION} \
    -archivePath ${__EXPORT_ARCHIVE_PATH} \
    CFBundleVersion=${__BUNDLE_BUILD_VERSION} \
    -destination generic/platform=ios \
    #CODE_SIGN_IDENTITY="${__CODE_SIGN_DISTRIBUTION}"
  fi

else

  if [[ ${__BUILD_CONFIGURATION} == "Debug" ]] ; then
    # step 1. Clean
    xcodebuild clean  -project ${__PROJECT_NAME}.xcodeproj \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION} \
    #-alltargets

    # step 2. Archive
    xcodebuild archive  -project ${__PROJECT_NAME}.xcodeproj \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION} \
    -archivePath ${__EXPORT_ARCHIVE_PATH} \
    CFBundleVersion=${__BUNDLE_BUILD_VERSION} \
    -destination generic/platform=ios \
    #CODE_SIGN_IDENTITY="${__CODE_SIGN_DEVELOPMENT}"

  elif [[ ${__BUILD_CONFIGURATION} == "Release" ]]; then
    # step 1. Clean
    xcodebuild clean  -project ${__PROJECT_NAME}.xcodeproj \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION} \
    -alltargets
    # step 2. Archive
    xcodebuild archive  -project ${__PROJECT_NAME}.xcodeproj \
    -scheme ${__SCHEME_NAME} \
    -configuration ${__BUILD_CONFIGURATION} \
    -archivePath ${__EXPORT_ARCHIVE_PATH} \
    CFBundleVersion=${__BUNDLE_BUILD_VERSION} \
    -destination generic/platform=ios \
    #CODE_SIGN_IDENTITY="${__CODE_SIGN_DISTRIBUTION}"
  fi
fi

# 检查是否构建成功
# xcarchive 实际是一个文件夹不是一个文件所以使用 -d 判断
if test -d "${__EXPORT_ARCHIVE_PATH}" ; then
  printMessage "项目构建成功 🚀 🚀 🚀"
else
  printMessage "项目构建失败 😢 😢 😢"
  exit 1
fi

printMessage "开始导出ipa文件"

xcodebuild -exportArchive -archivePath ${__EXPORT_ARCHIVE_PATH} \
-exportPath ${__EXPORT_IPA_PATH} \
-destination generic/platform=ios \
-exportOptionsPlist ${__EXPORT_OPTIONS_PLIST_PATH} \
-allowProvisioningUpdates

# 修改ipa文件名称
mv ${__EXPORT_IPA_PATH}/${__SCHEME_NAME}.ipa ${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa

# 检查文件是否存在
if test -f "${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa" ; then

  printMessage "导出 ${__IPA_NAME}.ipa 包成功 🎉 🎉 🎉"

  if [[ $__UPLOAD_IPA_OPTION -eq 1 ]]; then
    printMessage "您选择了不上传到内测网站"
  elif [[ $__UPLOAD_IPA_OPTION -eq 2 ]]; then

    # curl -F "file=@${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa" \
    # -F "uKey=$__PGYER_U_KEY" \
    # -F "_api_key=$__PGYER_API_KEY" \
    # "http://www.pgyer.com/apiv1/app/upload"
    
     echo "打包结束"

   variable=$(curl -F "file=@${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa" \
   -F "uKey=$__PGYER_U_KEY" \
   -F "_api_key=$__PGYER_API_KEY" \
   "http://www.pgyer.com/apiv1/app/upload" | jq)
   blank=$(echo $variable |tr -d '\n\r')
   echo $blank
   appQRCodeURL=$(echo $blank | jq -r .data.appQRCodeURL)
   appName=$(echo $blank | jq -r .data.appName)
   appVersion=$(echo $blank | jq -r .data.appVersion)
   appIdentifier=$(echo $blank | jq -r .data.appIdentifier)
   appCreated=$(echo $blank | jq -r .data.appCreated)
   echo '打包完成了'




   #钉钉发布通知
  curl "${__DINGTALK_WEBHOOK_URL}" \
-H 'Content-Type: application/json' \
-d "{
   \"msgtype\": \"markdown\",
   \"markdown\": {
       \"title\":\"打工包\",
       \"text\": \"#### Robot: app名称:'${appName}' \\n - appVersion: '${appVersion}'\\n - appIdentifier: '${appIdentifier}'\\n - ![screenshot]('${appQRCodeURL}')\\n - ######  [下载链接地址:'${appQRCodeURL}']('${appQRCodeURL}') \\n\"
   },
    \"at\": {
        \"atMobiles\": [
            \"13503049279\"
        ],
        \"atUserIds\": [
            \"user123\"
        ],
        \"isAtAll\": true
    }
}"
   

   printMessage "上传 ${__IPA_NAME}.ipa 包 到 pgyer 成功 🎉 🎉 🎉"

  elif [[ $__UPLOAD_IPA_OPTION -eq 3 ]]; then

    fir login -T ${__FIR_API_TOKEN}
    fir publish "${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa"

    printMessage "上传 ${__IPA_NAME}.ipa 包 到 fir 成功 🎉 🎉 🎉"

  elif [[ $__UPLOAD_IPA_OPTION -eq 4 ]]; then

    fir login -T ${__FIR_API_TOKEN}
    fir publish "${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa"

    printMessage "上传 ${__IPA_NAME}.ipa 包 到 fir 成功 🎉 🎉 🎉"

    curl -F "file=@{${__EXPORT_IPA_PATH}/${__IPA_NAME}.ipa}" \
    -F "uKey=$__PGYER_U_KEY" \
    -F "_api_key=$__PGYER_API_KEY" \
    "http://www.pgyer.com/apiv1/app/upload"

    printMessage "上传 ${__IPA_NAME}.ipa 包 到 pgyer 成功 🎉 🎉 🎉"

  fi

  # 自动打开文件夹
  if [[ $__IS_AUTO_OPENT_FILE_OPTION -eq 1 ]]; then
    open ${__EXPORT_IPA_PATH}
  fi

else
  printMessage "导出 ${__IPA_NAME}.ipa 包失败 😢 😢 😢"
  exit 1
fi

# 输出打包总用时
printMessage "使用YJShell脚本打包总耗时: ${SECONDS}s"

