###  先看readme

## 权限
1. 执行sudo spctl --master-disable
2. 开启所有来源权限
3. 修改config文件，填入相关信息进行打包

## 安装jq
1. brew install jq
2. 查看版本号： jq --version

# 先下载安装脚本
curl -fsSL https://gitee.com/cunkai/HomebrewCN/raw/master/Homebrew.sh > homebrew_install.sh

# 然后执行安装脚本
/bin/bash homebrew_install.sh


#如果xcode报错 执行
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer