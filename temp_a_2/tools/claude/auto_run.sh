#!/bin/bash

# 自动运行 Flutter 项目，启动后监控日志是否有运行时错误，有则用 claude -p 修复并重跑
# 用法:
#   ./tools/claude/auto_run.sh                          # 默认运行 (iPhone 模拟器)
#   ./tools/claude/auto_run.sh -d <device_id>           # 指定设备
#   ./tools/claude/auto_run.sh -m 5                     # 最大修复重试次数

set -euo pipefail

# ========== 配置 ==========
FLAVOR="TestEnv"
TARGET="lib/main_dev.dart"
MAX_RETRIES=5
DEVICE_ID=""
# 启动成功后等待多少秒来观察运行时错误
WATCH_SECONDS=15
LOG_FILE=""

# ========== 颜色定义 ==========
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[OK]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
print_error()   { echo -e "${RED}[ERROR]${NC} $1"; }
print_header()  { echo -e "${CYAN}==========================================${NC}"; echo -e "${CYAN}$1${NC}"; echo -e "${CYAN}==========================================${NC}"; }

# ========== 参数解析 ==========
usage() {
  cat << EOF
用法:
  $0 [选项]

选项:
  -d <device_id>    指定设备 ID (不指定则使用第一个可用 iOS 模拟器)
  -m <max_retries>  最大修复重试次数 (默认: $MAX_RETRIES)
  -w <seconds>      启动后观察运行时错误的等待秒数 (默认: $WATCH_SECONDS)
  -h                显示帮助信息

示例:
  $0                              # 默认运行
  $0 -d 1DF8CF46-xxxx             # 指定设备
  $0 -m 10                        # 最多重试 10 次
EOF
}

while getopts "d:m:w:h" opt; do
  case $opt in
    d) DEVICE_ID="$OPTARG" ;;
    m) MAX_RETRIES="$OPTARG" ;;
    w) WATCH_SECONDS="$OPTARG" ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

# ========== 获取项目根目录 ==========
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# ========== 自动选择设备 ==========
select_device() {
  if [ -n "$DEVICE_ID" ]; then
    print_info "使用指定设备: $DEVICE_ID"
    return
  fi

  print_info "自动选择 iOS 模拟器..."
  local simulators
  simulators=$(flutter devices 2>&1 | grep -i "iphone.*simulator" | head -1)

  if [ -z "$simulators" ]; then
    print_error "未找到 iOS 模拟器，请使用 -d 指定设备"
    flutter devices 2>&1
    exit 1
  fi

  DEVICE_ID=$(echo "$simulators" | grep -oE '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' | head -1)

  if [ -z "$DEVICE_ID" ]; then
    DEVICE_ID=$(echo "$simulators" | awk '{print $(NF-5)}' | tr -d '•')
  fi

  if [ -n "$DEVICE_ID" ]; then
    local device_name
    device_name=$(echo "$simulators" | sed 's/^[[:space:]]*//' | cut -d'(' -f1 | xargs)
    print_success "选择设备: $device_name ($DEVICE_ID)"
  else
    print_warning "无法自动解析设备 ID，请使用 -d 手动指定"
    flutter devices 2>&1
    exit 1
  fi
}

# ========== 从日志提取运行时/编译错误 ==========
extract_errors() {
  local log_file="$1"
  # 运行时错误: EXCEPTION, LateError, Error, NoSuchMethodError 等
  # 编译错误: lib/xxx.dart:x:y: Error, error •, Compilation failed, FAILED
  grep -E "(EXCEPTION CAUGHT|LateError|Error:|Error •|NoSuchMethodError|Unhandled Exception|═══.*Exception|Compilation failed|FAILED|lib/.*\.dart:[0-9]+:[0-9]+:.*[Ee]rror)" "$log_file" 2>/dev/null | head -100 || true
}

# ========== 使用 claude -p 修复错误 ==========
fix_with_claude() {
  local log_file="$1"
  local retry="$2"
  local errors
  errors=$(extract_errors "$log_file")

  if [ -z "$errors" ]; then
    print_warning "日志中未找到明确的错误信息"
    print_info "将完整日志末尾提供给 Claude 分析..."
    errors=$(tail -200 "$log_file")
  fi

  print_header "使用 Claude 自动修复 (第 $retry/$MAX_RETRIES 次重试)"
  echo ""

  local prompt
  read -r -d '' prompt << 'PROMPT_END' || true
你是一个 Flutter 项目错误修复专家。项目运行 `flutter run --flavor=TestEnv -t lib/main_dev.dart` 时出现了错误。

请根据以下错误日志修复所有错误：

--- 错误日志开始 ---
PROMPT_END

  prompt+="$errors"

  local prompt_footer
  read -r -d '' prompt_footer << 'PROMPT_END' || true
--- 错误日志结束 ---

修复要求:
1. 只修复 error/exception，不处理 warning 和 info
2. 不要做额外重构或添加新功能
3. 保持原有代码风格
4. 修复完成后确认所有文件已正确修改

开发规范:
- App 中所有面向用户的 UI 文案必须使用英文
- 所有 assets 资源引用必须使用 A.dart 或 B.dart 中的变量
- 不要添加新的依赖包
PROMPT_END

  prompt+="$prompt_footer"

  print_info "调用 Claude 修复错误..."
  claude -p --dangerously-skip-permissions "$prompt" < /dev/null
  return $?
}

# ========== 主流程 ==========
main() {
  print_header "Flutter Auto Run"
  echo ""

  select_device
  echo ""

  if ! command -v flutter &> /dev/null; then
    print_error "flutter 命令未找到，请确保 Flutter SDK 已安装"
    exit 1
  fi

  if ! command -v claude &> /dev/null; then
    print_error "claude 命令未找到，请确保 Claude Code CLI 已安装"
    exit 1
  fi

  RETRY_COUNT=0

  while true; do
    LOG_FILE="/tmp/flutter_run_$(date +%s).log"

    if [ $RETRY_COUNT -eq 0 ]; then
      print_header "首次运行"
    else
      print_header "第 $RETRY_COUNT 次重试运行"
    fi
    echo ""

    # 后台启动 flutter run，日志写入文件
    print_info "执行: flutter run --flavor=$FLAVOR -t $TARGET -d $DEVICE_ID"
    echo ""

    flutter run --flavor="$FLAVOR" -t "$TARGET" -d "$DEVICE_ID" > "$LOG_FILE" 2>&1 &
    local flutter_pid=$!

    # 实时显示日志输出
    tail -f "$LOG_FILE" &
    local tail_pid=$!

    # 等待应用启动或进程退出
    local launched=false
    local elapsed=0
    local max_wait=180  # 最多等 3 分钟编译启动

    while [ $elapsed -lt $max_wait ]; do
      # 检查 flutter 进程是否已退出（编译失败）
      if ! kill -0 "$flutter_pid" 2>/dev/null; then
        print_error "flutter run 进程已退出"
        break
      fi

      # 检测启动成功标志
      if grep -qE "Flutter run key commands|A Dart VM Service on.*is available" "$LOG_FILE" 2>/dev/null; then
        launched=true
        break
      fi

      sleep 2
      elapsed=$((elapsed + 2))
    done

    if [ "$launched" = true ]; then
      print_success "应用已启动，等待 ${WATCH_SECONDS}s 观察运行时错误..."
      sleep "$WATCH_SECONDS"
    fi

    # 停止 tail
    kill "$tail_pid" 2>/dev/null || true
    wait "$tail_pid" 2>/dev/null || true

    # 如果 flutter 还在跑，发送 q 退出
    if kill -0 "$flutter_pid" 2>/dev/null; then
      print_info "发送 q 命令退出应用..."
      echo "q" > "/proc/$flutter_pid/fd/0" 2>/dev/null || true
      # macOS 没有 /proc，用 kill 发 SIGTERM
      sleep 1
      kill "$flutter_pid" 2>/dev/null || true
      # 等待进程退出，最多 10s
      local wait_count=0
      while kill -0 "$flutter_pid" 2>/dev/null && [ $wait_count -lt 10 ]; do
        sleep 1
        wait_count=$((wait_count + 1))
      done
      # 强杀
      kill -9 "$flutter_pid" 2>/dev/null || true
      wait "$flutter_pid" 2>/dev/null || true
    fi

    # 显示完整日志末尾
    echo ""
    echo "--- 日志末尾 ---"
    tail -20 "$LOG_FILE"
    echo "--- 日志末尾 ---"
    echo ""

    # 检查日志中的错误
    local errors
    errors=$(extract_errors "$LOG_FILE")

    if [ -z "$errors" ]; then
      if [ "$launched" = true ]; then
        print_success "应用运行正常，无错误!"
        rm -f "$LOG_FILE"
        exit 0
      else
        print_error "编译/启动失败，但未匹配到错误模式"
        print_info "日志文件: $LOG_FILE"
        exit 1
      fi
    fi

    # 有错误，尝试修复
    RETRY_COUNT=$((RETRY_COUNT + 1))

    if [ $RETRY_COUNT -gt $MAX_RETRIES ]; then
      print_error "已达到最大重试次数 ($MAX_RETRIES)，停止修复"
      echo ""
      echo "$errors" | head -30
      echo ""
      print_info "日志文件: $LOG_FILE"
      exit 1
    fi

    echo ""
    print_warning "检测到运行时错误:"
    echo ""
    echo "$errors" | head -30
    echo ""

    if fix_with_claude "$LOG_FILE" "$RETRY_COUNT"; then
      print_success "Claude 修复完成，准备重新运行..."
      echo ""
      rm -f "$LOG_FILE"
    else
      print_error "Claude 修复过程失败"
      exit 1
    fi
  done
}

main "$@"
