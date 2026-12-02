#!/bin/bash

dart run ./tools/workflow/remove_test_env.dart

# 重新安装去掉依赖库根据schema 生成TestEnv 测试环境
cd ios && pod install && cd ..