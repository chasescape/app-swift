#!/bin/bash

# ============================================
# app-host 配置
# ============================================
TOKEN="cb474813590d6a4f810ce922756ccb0d2ec6065b"
BASE_URL="http://192.168.3.232:3001"           # 上传地址（局域网，速度快）
PUBLIC_BASE_URL="https://app-host.9527dolphin.online"  # 下载链接域名（HTTPS，iOS 分发需要）
PLAT_NAME="ios"                                 # 平台类型: ios / android
PLAT_NAME_CN="测试服"                            # 渠道名称
DELETE_OLD_PKG=true                             # 上传前是否删除旧包（解决 build 冲突）

# ============================================
# 获取脚本所在目录的父目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# 从 Info.plist 中读取 CFBundleName
INFO_PLIST="$PROJECT_ROOT/ios/Runner/Info.plist"

if [ ! -f "$INFO_PLIST" ]; then
    echo "错误: 找不到 Info.plist 文件: $INFO_PLIST"
    exit 1
fi

# 使用 PlistBuddy 读取应用名称
app=$(/usr/libexec/PlistBuddy -c "Print :CFBundleName" "$INFO_PLIST" 2>/dev/null)

if [ -z "$app" ]; then
    echo "错误: 无法从 Info.plist 中读取 CFBundleName"
    exit 1
fi

# 从 pubspec.yaml 读取版本信息
PUBSPEC_FILE="$PROJECT_ROOT/pubspec.yaml"

if [ ! -f "$PUBSPEC_FILE" ]; then
    echo "错误: 找不到 pubspec.yaml 文件: $PUBSPEC_FILE"
    exit 1
fi

# 读取版本信息 (格式: version: 1.0.1+2)
version_line=$(grep "^version:" "$PUBSPEC_FILE" | head -1)
if [ -z "$version_line" ]; then
    echo "错误: 无法从 pubspec.yaml 中读取版本信息"
    exit 1
fi

# 提取版本号和构建号
# 格式: version: 1.0.1+2
full_version=$(echo "$version_line" | sed 's/version: *//' | tr -d ' ')
version=$(echo "$full_version" | cut -d'+' -f1)
build_number=$(echo "$full_version" | cut -d'+' -f2)

# 如果没有构建号，使用1
if [ -z "$build_number" ] || [ "$build_number" = "$version" ]; then
    build_number="1"
fi

echo "检测到 IPA 文件名: ${app}.ipa"
echo "版本信息: ${version} (${build_number})"

# 检查 IPA 文件是否存在
IPA_PATH="$PROJECT_ROOT/build/ios/ipa/${app}.ipa"
if [ ! -f "$IPA_PATH" ]; then
    echo "错误: IPA 文件不存在: $IPA_PATH"
    exit 1
fi

# 自动生成版本注解
BUILD_DATE=$(date '+%Y-%m-%d %H:%M:%S')
GIT_BRANCH=$(git -C "$PROJECT_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
GIT_COMMIT=$(git -C "$PROJECT_ROOT" rev-parse --short HEAD 2>/dev/null || echo "unknown")
GIT_AUTHOR=$(git -C "$PROJECT_ROOT" log -1 --pretty=format:'%an' 2>/dev/null || echo "unknown")
GIT_MESSAGE=$(git -C "$PROJECT_ROOT" log -1 --pretty=format:'%s' 2>/dev/null || echo "unknown")

# 构建更新说明
UPDATE_DESCRIPTION="提交信息: ${GIT_MESSAGE} 
版本: ${version} (${build_number}) 
构建时间: ${BUILD_DATE} 
分支: ${GIT_BRANCH} 
提交: ${GIT_COMMIT} 
提交者: ${GIT_AUTHOR} "

echo "================================"
echo "版本更新说明:"
echo "$UPDATE_DESCRIPTION"
echo "================================"

# ============================================
# app-host 上传流程
# ============================================
APP_NAME="${app}"

echo "================================"
echo "开始上传到 app-host..."
echo "IPA 路径: $IPA_PATH"
echo "================================"

# 1. 创建/获取应用
echo "步骤 1/3: 创建/获取应用..."
app_response=$(curl -s --form token="$TOKEN" \
    --form name="$APP_NAME" \
    "$BASE_URL/api/apps")

echo "应用响应: $app_response"

# 提取 app_id (假设返回 JSON 格式 {"id":1, ...})
app_id=$(echo "$app_response" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -z "$app_id" ]; then
    echo -e "\033[0;31m✗ 获取应用 ID 失败\033[0m"
    exit 1
fi

echo -e "\033[0;32m✓ 应用 ID: $app_id\033[0m"

# 2. 创建/获取渠道
echo "步骤 2/3: 创建/获取渠道..."
plat_response=$(curl -s --form token="$TOKEN" \
    --form app_id="$app_id" \
    --form name="$PLAT_NAME_CN" \
    --form plat_name="$PLAT_NAME" \
    --form pkg_uniq=false \
    "$BASE_URL/api/plats")

echo "渠道响应: $plat_response"

# 提取 plat_id
plat_id=$(echo "$plat_response" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -z "$plat_id" ]; then
    echo -e "\033[0;31m✗ 获取渠道 ID 失败\033[0m"
    exit 1
fi

echo -e "\033[0;32m✓ 渠道 ID: $plat_id\033[0m"

# 2.5. 删除旧包（如果启用）
if [ "$DELETE_OLD_PKG" = true ]; then
    echo "步骤 2.5/3: 清理旧包..."
    # 注意: 当前 API 不支持查询包列表，这里只作为占位符
    # 实际删除逻辑需要服务端提供查询 API
fi

# 3. 上传包
echo "步骤 3/3: 上传 IPA 包..."
pkg_response=$(curl -s --form token="$TOKEN" \
    --form plat_id="$plat_id" \
    --form file="@$IPA_PATH" \
    "$BASE_URL/api/pkgs")

echo "上传响应: $pkg_response"

# 检查返回结果中是否包含错误标识
if echo "$pkg_response" | grep -qi "error\|fail\|错误"; then
    echo -e "\033[0;31m✗ 上传可能失败，请检查返回信息\033[0m"
    exit 1
fi

echo -e "\033[0;32m✓ 上传成功!\033[0m"

# 提取包 ID，生成包详情页链接
pkg_id=$(echo "$pkg_response" | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -n "$pkg_id" ]; then
    pkg_url="${PUBLIC_BASE_URL}/pkgs/${pkg_id}"
    echo "================================"
    echo -e "\033[0;32m包详情链接:\033[0m"
    echo "$pkg_url"
    echo "================================"

    # 复制到粘贴板
    echo "$pkg_url" | pbcopy
    echo -e "\033[0;32m✓ 链接已复制到粘贴板\033[0m"
fi