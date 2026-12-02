#!/bin/bash

#############################################
# 步骤2: 运行继承脚本
# 从上级项目继承代码和配置
#############################################

set -e  # 遇到错误时退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${NC}→ $1${NC}"
}

# 检查参数
if [ -z "$1" ]; then
    print_error "缺少参数: ProjectK 项目名称"
    echo ""
    echo "用法: $0 <ProjectK>"
    echo "示例: $0 bano"
    exit 1
fi

PROJECT_K="$1"
PROJECT_K_PATH="../${PROJECT_K}"

echo "=========================================="
echo "步骤2: 运行继承脚本"
echo "=========================================="
echo ""

# 1. 获取当前项目绝对路径
CURRENT_PATH=$(pwd)
print_info "当前项目路径: ${CURRENT_PATH}"

# 2. 检查 ProjectK 目录是否存在
print_info "检查 ProjectK 目录: ${PROJECT_K_PATH}"

if [ ! -d "${PROJECT_K_PATH}" ]; then
    print_error "ProjectK 目录不存在: ${PROJECT_K_PATH}"
    echo ""
    print_warning "请确认项目名称是否正确"
    exit 1
fi

print_success "ProjectK 目录存在"
echo ""

# 3. 检查 ProjectK 的 new.sh 脚本是否存在
NEW_SH="${PROJECT_K_PATH}/tools/new.sh"

if [ ! -f "${NEW_SH}" ]; then
    print_error "ProjectK 的 new.sh 脚本不存在: ${NEW_SH}"
    exit 1
fi

# 4. 执行继承脚本
print_info "执行继承脚本..."
echo ""
echo "执行命令: bash -c 'cd ${PROJECT_K_PATH} && ./tools/new.sh ${CURRENT_PATH}'"
echo ""

bash -c "cd ${PROJECT_K_PATH} && ./tools/new.sh ${CURRENT_PATH}"

# 检查执行结果
if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    print_success "步骤2 完成"
    echo "=========================================="
    echo ""
    echo "请检查脚本输出，确认以下内容："
    echo ""
    echo "1. 依赖冲突检查（最重要）"
    echo "   - 查找 'version solving failed' 或 'flutter pub get 失败'"
    echo "   - 如果发现依赖冲突，必须立即停止并解决"
    echo ""
    echo "2. A面敏感依赖检查"
    echo "   - 确认是否需要这些依赖"
    echo ""
    echo "3. 资源替换提示"
    echo "   - 记录 logo 和登录背景资源的映射关系"
    echo ""
    echo "4. Podfile 更新"
    echo "   - 记录添加的 iOS 依赖"
    echo ""
else
    echo ""
    print_error "步骤2 执行失败"
    exit 1
fi
