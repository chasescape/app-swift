#!/bin/bash

# 将整个package目录拷贝到lib下
cp -a package lib/

# 执行清除混淆的命名
echo "1 删除混淆 clean_confuse"
dart run build_runner build -c clean_confuse

# 再将整个package目录搬回去
rm -rf package
mv lib/package package
