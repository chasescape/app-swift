#!/bin/bash

. ./build_util.sh

beforeBuild

if [ -f "${product_machine_flag_file}" ];then
  # 生产环境 打包前确保项目干净
  bash -c ./tools/impeller_toggle.sh
fi