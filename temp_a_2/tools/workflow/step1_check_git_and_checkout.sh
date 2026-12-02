#!/bin/bash

#############################################
# 步骤1: 检查 Git 状态、项目初始化状态并切换分支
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

echo "=========================================="
echo "步骤1: 检查 Git 状态、项目初始化状态并切换分支"
echo "=========================================="
echo ""

# 1. 检查 Git 状态
print_info "检查 Git 工作区状态..."
GIT_STATUS=$(git status --porcelain 2>&1 || true)

if [ -n "$GIT_STATUS" ]; then
    print_error "Git 工作区不干净！"
    echo ""
    echo "当前有未提交的更改："
    git status --short
    echo ""
    print_warning "请先提交或暂存所有更改后再继续"
    exit 1
fi

print_success "Git 工作区干净"
echo ""

# 2. 检查 project.json 是否存在
print_info "检查项目初始化状态..."

if [ ! -f "project.json" ]; then
    print_error "未找到 project.json 文件"
    echo ""
    print_warning "请先运行 'project.sh init' 初始化项目信息"
    exit 1
fi

print_success "project.json 文件存在"
echo ""

# 3. 切换到 feature/b 分支
print_info "切换到 feature/b 分支..."

# 检查分支是否已存在
if git rev-parse --verify feature/b >/dev/null 2>&1; then
    # 分支存在，直接切换
    git checkout feature/b
    print_success "已切换到 feature/b 分支"
else
    # 分支不存在，直接创建
    print_warning "feature/b 分支不存在, 进行创建"
    git checkout -b feature/b
    print_success "已创建并切换到 feature/b 分支"
fi

echo ""
echo "=========================================="
print_success "步骤1 完成"
echo "=========================================="
echo ""
echo "当前状态:"
echo "  - Git 工作区: 干净"
echo "  - project.json: 存在"
echo "  - 当前分支: $(git branch --show-current)"
echo ""
