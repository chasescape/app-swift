#!/bin/bash

# create new project
# 1. create new project based on current project template: ./tools/new.sh NewProjectName
# 2. init project from url: ./tools/new.sh http://example.com/project.git

USAGE() {
	#显示帮助信息的函数
	cat << EOF
用法：
  1. 以当前项目为模版创建新项目: $0 新项目名
     例如: $0 Leco
  2. 从链接初始化项目: $0 项目链接(http开头)
     例如: $0 http://example.com/project.git
EOF
}

if [ -z "$1" ]; then
  USAGE
  exit 1
fi



create_new_project() {
  local new_project_name="$1"
  # 如果目录已经存在 提示退出
  if [ -d "../${new_project_name}" ]; then
    echo "目录 ${new_project_name} 已经存在"
    exit 1
  fi


  mkdir ../${new_project_name}


  git archive --format tar -o ../${new_project_name}/${new_project_name}.tar HEAD

  cur_dir=$(pwd)
  cd ../${new_project_name}
  tar xf ../${new_project_name}/${new_project_name}.tar
  rm ../${new_project_name}/${new_project_name}.tar

  # 初始化项目
  ./tools/init_project.sh

  # 将lib/temp_a_2 改为合适目录
  # 将 new_project_name 转换为小写
  new_project_name_lower=$(echo "$new_project_name" | tr '[:upper:]' '[:lower:]')

  # 使用小写名称重命名目录
  mv lib/temp_a_2 lib/${new_project_name_lower}

  # 删除.gitkeep文件
  rm -f assets/temp_a_2/.gitkeep

  git init
  git add .
  git commit -m "feat: init project"
  git checkout -b develop

  echo -e "\n\n"
#  echo "../$new_project_name"

}


after_create_tips() {
  echo "1. 根据项目文档，填充api_hash.txt"
  echo "2. 运行 ./tools/map_key.sh api_hash.txt"
  echo "3. 根据README.md的全局搜索替换，进行域名等配置替换"
  echo "4. 添加权限描述。 NSMicrophoneUsageDescription NSPhotoLibraryUsageDescription NSCameraUsageDescription NSUserTrackingUsageDescription NSSpeechRecognitionUsageDescription"
}


create_project_with_link() {
  local link="$1"
  echo "Function create_project_with_link called with: $link"
  
  if ! command -v project.sh &> /dev/null; then
      echo "Error: project.sh is not installed or not in the PATH."
      exit 1
  fi



  # 调用 project.sh init 生成 project.json
  project.sh init "$link"
  
  # 检查 project.json 是否生成
  if [ ! -f "project.json" ]; then
      echo "Error: project.json was not generated."
      exit 1
  fi
  
  # 从 project.json 中提取 App 字段
  app_name=$(grep -o '"App"[[:space:]]*:[[:space:]]*"[^"]*"' project.json | sed 's/"App"[[:space:]]*:[[:space:]]*"\([^"]*\)"/\1/')
  
  if [ -z "$app_name" ]; then
      echo "Error: Could not extract App name from project.json."
      exit 1
  fi
  
  echo "Extracted App name: $app_name"

  cur_dir=$(pwd)
  # 调用 create_new_project
  create_new_project "$app_name"
  mv "${cur_dir}/project.json" project.json

  
  # 1. 执行占位符替换
  echo "🔄 开始替换项目占位符..."
  dart run tools/_new/replace_project_placeholders.dart

  if [ $? -eq 0 ]; then
    echo "✅ 占位符替换成功"

    # 提交替换后的更改
    git add .
    git commit -m "feat: 替换包名"
  else
    echo "❌ 占位符替换失败"
  fi
  
  # 2. 下载api_hash.txt
  project.sh api_map
  ./tools/map_key.sh api_hash.txt
  git add .
  git commit -m "feat: 处理api映射"

  # 3. 替换main的域名
  dart run tools/_new/update_main_config.dart
  git add .
  git commit -m "feat: 替换main文件域名"

  # 4. 添加权限描述
  # NSMicrophoneUsageDescription NSPhotoLibraryUsageDescription NSCameraUsageDescription NSUserTrackingUsageDescription NSSpeechRecognitionUsageDescription
  echo "🔄 添加iOS权限描述..."
  ./tools/add_ios_permissions.sh
  if [ $? -eq 0 ]; then
    git add .
    git commit -m "feat: 添加iOS权限描述"
  else
    echo "❌ iOS权限描述添加失败"
  fi

  # 5 下载依赖
  flutter pub get && cd ios && pod install && cd ..

  # 6. 创建代码仓库
  echo "🔄 创建代码仓库..."
  project.sh code_up "$app_name"
  if [ $? -eq 0 ]; then
    echo "✅ 代码仓库创建成功"
    git add .
    git commit -m "feat: 创建代码仓库"
  else
    echo "❌ 代码仓库创建失败"
  fi
}

project_info="$1"

if [[ "$project_info" == http* ]]; then
  create_project_with_link "$project_info"

else
  create_new_project "$project_info"
  after_create_tips

  # 创建代码仓库
  echo "🔄 创建代码仓库..."
  project.sh code_up "$project_info"
  if [ $? -eq 0 ]; then
    echo "✅ 代码仓库创建成功"
    git add .
    git commit -m "feat: 创建代码仓库"
  else
    echo "❌ 代码仓库创建失败"
  fi
fi