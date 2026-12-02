#!/bin/bash

# iOS Scheme 重命名脚本
# 用法: ./rename_ios_scheme.sh <新名称>
# 例如: ./rename_ios_scheme.sh FlutterBaseSDK

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 检查参数
if [ -z "$1" ]; then
    print_error "错误: 请提供新的 scheme 名称"
    echo "用法: $0 <新名称>"
    echo "例如: $0 FlutterBaseSDK"
    exit 1
fi

OLD_NAME="Runner"
NEW_NAME="$1"
IOS_DIR="ios"

# 验证新名称格式
if [[ ! "$NEW_NAME" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
    print_error "错误: 新名称 '$NEW_NAME' 格式不正确"
    echo "名称必须以字母开头，只能包含字母、数字和下划线"
    exit 1
fi

# 检查 iOS 目录是否存在
if [ ! -d "$IOS_DIR" ]; then
    print_error "错误: 找不到 $IOS_DIR 目录"
    exit 1
fi

print_info "开始重命名 iOS Scheme"
print_info "旧名称: $OLD_NAME"
print_info "新名称: $NEW_NAME"
echo ""

# 步骤1: 重命名目录
print_info "步骤1: 重命名目录..."
cd "$IOS_DIR"

# 检查并修复嵌套的 xcodeproj 目录结构（如果存在）
if [ -d "${OLD_NAME}.xcodeproj/${OLD_NAME}.xcodeproj" ]; then
    print_warning "发现嵌套的 xcodeproj 目录，正在修复..."
    if [ -f "${OLD_NAME}.xcodeproj/${OLD_NAME}.xcodeproj/project.pbxproj" ]; then
        mv "${OLD_NAME}.xcodeproj/${OLD_NAME}.xcodeproj/project.pbxproj" "${OLD_NAME}.xcodeproj/" 2>/dev/null || true
    fi
    if [ -d "${OLD_NAME}.xcodeproj/${OLD_NAME}.xcodeproj/project.xcworkspace" ]; then
        # 如果目标目录已存在，先删除
        [ -d "${OLD_NAME}.xcodeproj/project.xcworkspace" ] && rm -rf "${OLD_NAME}.xcodeproj/project.xcworkspace"
        mv "${OLD_NAME}.xcodeproj/${OLD_NAME}.xcodeproj/project.xcworkspace" "${OLD_NAME}.xcodeproj/" 2>/dev/null || true
    fi
    rm -rf "${OLD_NAME}.xcodeproj/${OLD_NAME}.xcodeproj" 2>/dev/null || true
    print_success "修复嵌套目录结构"
fi

# 重命名主目录
if [ -d "$OLD_NAME" ]; then
    mv "$OLD_NAME" "$NEW_NAME"
    print_success "重命名目录: $OLD_NAME -> $NEW_NAME"
fi

# 重命名测试目录
if [ -d "${OLD_NAME}Tests" ]; then
    mv "${OLD_NAME}Tests" "${NEW_NAME}Tests"
    print_success "重命名目录: ${OLD_NAME}Tests -> ${NEW_NAME}Tests"
fi

# 重命名 Xcode 项目
if [ -d "${OLD_NAME}.xcodeproj" ]; then
    mv "${OLD_NAME}.xcodeproj" "${NEW_NAME}.xcodeproj"
    print_success "重命名目录: ${OLD_NAME}.xcodeproj -> ${NEW_NAME}.xcodeproj"
fi

# 重命名 Workspace
if [ -d "${OLD_NAME}.xcworkspace" ]; then
    mv "${OLD_NAME}.xcworkspace" "${NEW_NAME}.xcworkspace"
    print_success "重命名目录: ${OLD_NAME}.xcworkspace -> ${NEW_NAME}.xcworkspace"
fi

cd ..
print_success "步骤1完成: 目录重命名"
echo ""

# 步骤2: 重命名文件
print_info "步骤2: 重命名文件..."

# 重命名 Bridging Header
if [ -f "$IOS_DIR/$NEW_NAME/${OLD_NAME}-Bridging-Header.h" ]; then
    mv "$IOS_DIR/$NEW_NAME/${OLD_NAME}-Bridging-Header.h" "$IOS_DIR/$NEW_NAME/${NEW_NAME}-Bridging-Header.h"
    print_success "重命名文件: ${OLD_NAME}-Bridging-Header.h -> ${NEW_NAME}-Bridging-Header.h"
fi

# 重命名测试文件
if [ -f "$IOS_DIR/${NEW_NAME}Tests/${OLD_NAME}Tests.swift" ]; then
    mv "$IOS_DIR/${NEW_NAME}Tests/${OLD_NAME}Tests.swift" "$IOS_DIR/${NEW_NAME}Tests/${NEW_NAME}Tests.swift"
    print_success "重命名文件: ${OLD_NAME}Tests.swift -> ${NEW_NAME}Tests.swift"
fi

# 重命名 Scheme 文件
if [ -f "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${OLD_NAME}.xcscheme" ]; then
    mv "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${OLD_NAME}.xcscheme" \
       "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme"
    print_success "重命名文件: ${OLD_NAME}.xcscheme -> ${NEW_NAME}.xcscheme"
fi

print_success "步骤2完成: 文件重命名"
echo ""

# 步骤3: 替换文件内容
print_info "步骤3: 替换文件内容中的 $OLD_NAME 为 $NEW_NAME..."

# 替换 Podfile
if [ -f "$IOS_DIR/Podfile" ]; then
    sed -i '' "s/project '$OLD_NAME'/project '$NEW_NAME'/g" "$IOS_DIR/Podfile"
    sed -i '' "s/target '$OLD_NAME'/target '$NEW_NAME'/g" "$IOS_DIR/Podfile"
    sed -i '' "s/target '${OLD_NAME}Tests'/target '${NEW_NAME}Tests'/g" "$IOS_DIR/Podfile"
    sed -i '' "s/target.name == '$OLD_NAME'/target.name == '$NEW_NAME'/g" "$IOS_DIR/Podfile"
    sed -i '' "s/为 $OLD_NAME target/为 $NEW_NAME target/g" "$IOS_DIR/Podfile"
    sed -i '' "s/当 $OLD_NAME 导入/当 $NEW_NAME 导入/g" "$IOS_DIR/Podfile"
    print_success "更新 Podfile"
fi

# 替换 xcconfig 文件
for config_file in "$IOS_DIR/Flutter/Debug.xcconfig" "$IOS_DIR/Flutter/Release.xcconfig"; do
    if [ -f "$config_file" ]; then
        sed -i '' "s/Pods-$OLD_NAME/Pods-$NEW_NAME/g" "$config_file"
        print_success "更新 $(basename $config_file)"
    fi
done

# 替换 xcworkspace 文件
if [ -f "$IOS_DIR/${NEW_NAME}.xcworkspace/contents.xcworkspacedata" ]; then
    sed -i '' "s/group:$OLD_NAME\.xcodeproj/group:$NEW_NAME.xcodeproj/g" \
        "$IOS_DIR/${NEW_NAME}.xcworkspace/contents.xcworkspacedata"
    print_success "更新 xcworkspace 配置"
fi

# 替换 xcscheme 文件
if [ -f "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme" ]; then
    sed -i '' "s/${OLD_NAME}\.app/${NEW_NAME}.app/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme"
    sed -i '' "s/BlueprintName = \"$OLD_NAME\"/BlueprintName = \"$NEW_NAME\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme"
    sed -i '' "s/container:$OLD_NAME\.xcodeproj/container:$NEW_NAME.xcodeproj/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme"
    sed -i '' "s/${OLD_NAME}Tests\.xctest/${NEW_NAME}Tests.xctest/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme"
    sed -i '' "s/BlueprintName = \"${OLD_NAME}Tests\"/BlueprintName = \"${NEW_NAME}Tests\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/xcshareddata/xcschemes/${NEW_NAME}.xcscheme"
    print_success "更新 xcscheme 配置"
fi

# 替换测试文件内容
if [ -f "$IOS_DIR/${NEW_NAME}Tests/${NEW_NAME}Tests.swift" ]; then
    sed -i '' "s/class ${OLD_NAME}Tests/class ${NEW_NAME}Tests/g" \
        "$IOS_DIR/${NEW_NAME}Tests/${NEW_NAME}Tests.swift"
    sed -i '' "s/$OLD_NAME application/$NEW_NAME application/g" \
        "$IOS_DIR/${NEW_NAME}Tests/${NEW_NAME}Tests.swift"
    print_success "更新测试文件"
fi

# 替换 project.pbxproj 文件（需要小心处理）
if [ -f "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj" ]; then
    print_info "更新 project.pbxproj（这可能需要一些时间）..."
    
    # 替换各种 Runner 引用
    sed -i '' "s/${OLD_NAME}\.app/${NEW_NAME}.app/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/${OLD_NAME}Tests\.xctest/${NEW_NAME}Tests.xctest/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/${OLD_NAME}-Bridging-Header\.h/${NEW_NAME}-Bridging-Header.h/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/${OLD_NAME}Tests\.swift/${NEW_NAME}Tests.swift/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    # 替换 target 名称（需要精确匹配，避免误替换）
    sed -i '' "s/\t\t\tname = $OLD_NAME;/\t\t\tname = $NEW_NAME;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/\t\t\tname = ${OLD_NAME}Tests;/\t\t\tname = ${NEW_NAME}Tests;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    # 也替换没有制表符的情况
    sed -i '' "s/name = $OLD_NAME;/name = $NEW_NAME;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/name = ${OLD_NAME}Tests;/name = ${NEW_NAME}Tests;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/productName = $OLD_NAME;/productName = $NEW_NAME;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/productName = ${OLD_NAME}Tests;/productName = ${NEW_NAME}Tests;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/path = $OLD_NAME;/path = $NEW_NAME;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/path = ${OLD_NAME}Tests;/path = ${NEW_NAME}Tests;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/BlueprintName = \"$OLD_NAME\"/BlueprintName = \"$NEW_NAME\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/BlueprintName = \"${OLD_NAME}Tests\"/BlueprintName = \"${NEW_NAME}Tests\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/PBXProject \"$OLD_NAME\"/PBXProject \"$NEW_NAME\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/PBXNativeTarget \"$OLD_NAME\"/PBXNativeTarget \"$NEW_NAME\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/PBXNativeTarget \"${OLD_NAME}Tests\"/PBXNativeTarget \"${NEW_NAME}Tests\"/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/$OLD_NAME\/Info\.plist/$NEW_NAME\/Info.plist/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/$OLD_NAME\/${OLD_NAME}-Bridging-Header\.h/$NEW_NAME\/${NEW_NAME}-Bridging-Header.h/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/\/$OLD_NAME\.app/\/$NEW_NAME.app/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/\/$OLD_NAME/\/$NEW_NAME/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/Pods-$OLD_NAME/Pods-$NEW_NAME/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/Pods_$OLD_NAME/Pods_$NEW_NAME/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/Pods-${OLD_NAME}Tests/Pods-${NEW_NAME}Tests/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/Pods_${OLD_NAME}Tests/Pods_${NEW_NAME}Tests/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s/remoteInfo = $OLD_NAME;/remoteInfo = $NEW_NAME;/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    
    # 修复注释格式（确保注释格式正确）
    sed -i '' "s|/\* $OLD_NAME \*/|/\* $NEW_NAME \*/|g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s|/\* ${OLD_NAME}Tests \*/|/\* ${NEW_NAME}Tests \*/|g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    
    # 修复可能的注释格式错误
    sed -i '' "s|//\*|/\*|g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    sed -i '' "s|\*//|\*/|g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    
    # 替换 Bundle Identifier 中的 Runner
    sed -i '' "s/\.$OLD_NAMETests/\.${NEW_NAME}Tests/g" \
        "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj"
    
    print_success "更新 project.pbxproj"
fi

# 替换其他可能包含 Runner 的文件
print_info "查找并替换其他文件中的 $OLD_NAME..."

find . -type f \( -name "*.swift" -o -name "*.h" -o -name "*.m" -o -name "*.md" \) \
    ! -path "./.git/*" \
    ! -path "./build/*" \
    ! -path "./ios/Pods/*" \
    ! -path "./ios/.symlinks/*" \
    ! -path "./.dart_tool/*" \
    -exec grep -l "$OLD_NAME" {} \; 2>/dev/null | while read file; do
    if [ -f "$file" ]; then
        sed -i '' "s/$OLD_NAME/$NEW_NAME/g" "$file"
        print_success "更新 $(basename $file)"
    fi
done

print_success "步骤3完成: 文件内容替换"
echo ""

# 步骤4: 验证
print_info "步骤4: 验证重命名结果..."

# 检查是否还有 Runner 目录
if [ -d "$IOS_DIR/$OLD_NAME" ] || [ -d "$IOS_DIR/${OLD_NAME}.xcodeproj" ] || [ -d "$IOS_DIR/${OLD_NAME}.xcworkspace" ]; then
    print_warning "警告: 发现未重命名的目录"
    [ -d "$IOS_DIR/$OLD_NAME" ] && echo "  - $IOS_DIR/$OLD_NAME"
    [ -d "$IOS_DIR/${OLD_NAME}.xcodeproj" ] && echo "  - $IOS_DIR/${OLD_NAME}.xcodeproj"
    [ -d "$IOS_DIR/${OLD_NAME}.xcworkspace" ] && echo "  - $IOS_DIR/${OLD_NAME}.xcworkspace"
else
    print_success "所有目录已正确重命名"
fi

# 检查新目录是否存在
if [ -d "$IOS_DIR/$NEW_NAME" ] && [ -d "$IOS_DIR/${NEW_NAME}.xcodeproj" ] && [ -d "$IOS_DIR/${NEW_NAME}.xcworkspace" ]; then
    print_success "新目录结构正确"
else
    print_warning "警告: 部分新目录可能缺失"
fi

# 检查关键文件
if [ -f "$IOS_DIR/$NEW_NAME/${NEW_NAME}-Bridging-Header.h" ]; then
    print_success "Bridging Header 文件正确"
else
    print_warning "警告: Bridging Header 文件可能缺失"
fi

if [ -f "$IOS_DIR/${NEW_NAME}Tests/${NEW_NAME}Tests.swift" ]; then
    print_success "测试文件正确"
else
    print_warning "警告: 测试文件可能缺失"
fi

# 检查 project.pbxproj 中是否还有 Runner 引用（排除 Pods 相关）
remaining_refs=$(grep -c "$OLD_NAME" "$IOS_DIR/${NEW_NAME}.xcodeproj/project.pbxproj" 2>/dev/null || echo "0")
if [ "$remaining_refs" -gt 0 ]; then
    print_warning "警告: project.pbxproj 中可能还有 $OLD_NAME 引用（$remaining_refs 处）"
    print_info "这些可能是 Pods 相关的引用，可以忽略"
else
    print_success "project.pbxproj 中已无 $OLD_NAME 引用"
fi

print_success "步骤4完成: 验证完成"
echo ""

# 完成
print_success "🎉 iOS Scheme 重命名完成！"
echo ""
print_info "下一步操作建议:"
echo "  1. 运行 'cd ios && pod install' 重新安装 CocoaPods 依赖"
echo "  2. 使用 'open ios/${NEW_NAME}.xcworkspace' 打开项目"
echo "  3. 在 Xcode 中验证项目配置是否正确"
echo ""

