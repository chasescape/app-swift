#!/bin/bash

# 切换线上H5版本脚本
# 用法: ./switch_h5_line.sh [h5_path]
# 示例: ./switch_h5_line.sh /h5_web/app/

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# API配置
API_BASE_URL="http://test-dyadm-api.iohubonline.club"
AUTH_TOKEN="Bearer eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiJmZW5nc2ljaGVuZyIsImNyZWF0ZWQiOjE3NTMxODYyODU0OTUsImV4cCI6NDkwODg1OTg4NX0.Ckah0inyLIaiyanYr0RO2cf7qrGK89s6LQ1QVVfW59SX98W-LFYg8YPZQ0Fo0c42rafBHVIKWCUlyDecyjX5LA"

# 获取脚本所在目录的父目录的父目录（项目根目录）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
PROJECT_JSON="$PROJECT_ROOT/project.json"

echo -e "${GREEN}=== 切换为线上H5版本 ===${NC}"
echo ""

# 1. 从project.json获取测试环境包名
if [ ! -f "$PROJECT_JSON" ]; then
    echo -e "${RED}错误: 找不到 project.json 文件${NC}"
    exit 1
fi

PACKAGE_CODE=$(python3 -c "import json; data=json.load(open('$PROJECT_JSON')); print(data['test']['iosPkg'])")

if [ -z "$PACKAGE_CODE" ]; then
    echo -e "${RED}错误: 无法从 project.json 获取包名${NC}"
    exit 1
fi

echo -e "${YELLOW}包名:${NC} $PACKAGE_CODE"
echo ""

# 2. 获取包配置信息
echo -e "${YELLOW}正在获取包配置信息...${NC}"
RESPONSE=$(curl -s 'http://test-dyadm-api.iohubonline.club/app-setting/package/list' \
  -H 'Accept: */*' \
  -H 'Accept-Language: zh-CN,zh;q=0.9,en-US;q=0.8,en;q=0.7' \
  -H "Authorization: $AUTH_TOKEN" \
  -H 'Content-Type: application/json;charset=UTF-8' \
  -H 'User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36' \
  --data-raw "{\"packageCode\":\"$PACKAGE_CODE\",\"limit\":50,\"page\":1}" \
  --insecure)

# 检查响应是否成功
if [ -z "$RESPONSE" ]; then
    echo -e "${RED}错误: API请求失败${NC}"
    exit 1
fi

# 使用 python 解析 JSON（macOS 自带 python）
PACKAGE_DATA=$(echo "$RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    if data.get('code') == 0 and data.get('data', {}).get('records'):
        print(json.dumps(data['data']['records'][0]))
    else:
        print('ERROR: ' + data.get('msg', 'Unknown error'))
        sys.exit(1)
except Exception as e:
    print('ERROR: ' + str(e))
    sys.exit(1)
")

if [[ "$PACKAGE_DATA" == ERROR:* ]]; then
    echo -e "${RED}$PACKAGE_DATA${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 成功获取包配置信息${NC}"
echo ""

# 3. 获取或使用参数中的H5路径
H5_PATH="${1:-/h5_web/app/}"
echo -e "${YELLOW}H5路径:${NC} $H5_PATH"
echo ""

# 4. 更新配置
echo -e "${YELLOW}正在更新H5配置...${NC}"

# 使用 python 更新 appExtDataJson
UPDATED_DATA=$(echo "$PACKAGE_DATA" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    # 更新 appExtDataJson
    if 'appExtDataJson' not in data:
        data['appExtDataJson'] = {}
    data['appExtDataJson']['config_game_tab_open'] = '1'
    data['appExtDataJson']['config_h5app_urlpath'] = '$H5_PATH'
    print(json.dumps(data))
except Exception as e:
    print('ERROR: ' + str(e), file=sys.stderr)
    sys.exit(1)
")

if [ -z "$UPDATED_DATA" ]; then
    echo -e "${RED}错误: 更新配置失败${NC}"
    exit 1
fi

# 5. 提交更新
UPDATE_RESPONSE=$(curl -s 'http://test-dyadm-api.iohubonline.club/app-setting/package/change' \
  -H 'Accept: */*' \
  -H 'Accept-Language: zh-CN,zh;q=0.9,en-US;q=0.8,en;q=0.7' \
  -H "Authorization: $AUTH_TOKEN" \
  -H 'Content-Type: application/json;charset=UTF-8' \
  -H 'User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36' \
  --data-raw "$UPDATED_DATA" \
  --insecure)

# 检查更新结果
UPDATE_SUCCESS=$(echo "$UPDATE_RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    if data.get('code') == 0:
        print('SUCCESS')
    else:
        print('ERROR: ' + data.get('msg', 'Unknown error'))
except Exception as e:
    print('ERROR: ' + str(e))
" 2>/dev/null)

if [[ "$UPDATE_SUCCESS" == "SUCCESS" ]]; then
    echo -e "${GREEN}✓ H5版本切换成功！${NC}"
    echo ""
    echo -e "${GREEN}配置详情:${NC}"
    echo -e "  包名: ${YELLOW}$PACKAGE_CODE${NC}"
    echo -e "  H5路径: ${YELLOW}$H5_PATH${NC}"
    echo -e "  游戏Tab开关: ${YELLOW}开启${NC}"
else
    echo -e "${RED}✗ H5版本切换失败${NC}"
    echo -e "${RED}$UPDATE_SUCCESS${NC}"
    exit 1
fi
