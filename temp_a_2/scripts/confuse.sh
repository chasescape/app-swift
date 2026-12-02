#! /bin/bash

echo "1 删除混淆 clean_confuse"
dart run build_runner build -c clean_confuse

echo "2 打乱顺序 class_shuffle_method"
dart run build_runner build -c class_shuffle_method

echo "3 增加class method class_add_method"
dart run build_runner build -c class_add_method

echo "4 增加part method with_part"
dart run build_runner build -c with_part