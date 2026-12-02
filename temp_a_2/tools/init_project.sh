#!/bin/bash

SCENE="$1"

# 生成接口映射map (simple_new_by_claude 场景跳过)
if [ "$SCENE" != "simple_new_by_claude" ]; then
  ./tools/map_key.sh ./api_hash.txt
fi

# 更换模版xcode工程的id
dart run tools/_argo_size/xcode_id_change.dart

# 生成隐私追踪代码
dart run tools/_ios_template/track.dart