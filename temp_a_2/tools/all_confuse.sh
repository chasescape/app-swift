#!/bin/bash

# 将整个package目录拷贝到lib下
cp -a package lib/

# 执行清除混淆的命名
./scripts/confuse.sh

# 再将整个package目录搬回去
rm -rf package
mv lib/package package
