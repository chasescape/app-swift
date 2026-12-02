# temp_a_2

A 面开发基本架构项目, (基于flutter 3.24.3)

## **注意打包前请把改动文件提交到 Git 仓库，不然会消失掉**

#### 使用模板工程创建新项目

- 拉该项目最新 develop 分支代码
- 导出纯净项目。git archive --format zip -o ../target_project_name.zip HEAD
- 解压 target_project_name.zip，进入目录，git 初始化。 cd target_project_name && git init
- 在 codeup 创建新项目，然后设置新项目远程地址。git remote add origin git@codeup.aliyun.com/xxxxx.git
- 推送代码到远程。git add . && git commit -m "feat: init project" && git push -u origin master

## 使用操作

基本目录结构不改变，严格按照这个目录结构，要改变目录自行搜索对应的文件改变，在使用前请
全局搜索替换
net.funny.temp.preview (测试环境包名)
net.funny.temp.product （生产环境包名）
temp_a_2  项目名  （小写）
TempA2  包显示名称 (一般首字母大写)


#### [IOS 项目配置][项目工程配置&打包说明]

- 闪屏页配置 选配
- 证书配置
- [ios 隐私追踪配置][A面开发说明]

#### [Android 项目配置][项目工程配置&打包说明]

- 运行前需配置以下内容
- 在 Android 目录生成以下文件
- 请按文档上生成 Android 签名文件,基本生成一个 jks 就行，命名为项目名.jks
- 请按文档上生成 key.properties 文件

#### [权限配置][ios权限说明]

- ios 权限配置需严格配置，用不到的权限就注解掉，说明也是

  - ios/Podfile 中开启对应的配置
  - ios/Runner/Info.plist 中添加相应的权限说明(英文说明)

- Android 权限配置

  - android/app/src/main/AndroidManifest.xml

#### [原生 APP 图标更换][项目工程配置&打包说明]

#### 初始化项目
##### 1. 从项目文档获取api混淆映射，添加项目的api_hash.txt 
##### 2. 执行项目初始化脚本 
```
  ./tools/init_project.sh

```
  脚本处理事情: 
    1. 根据api_hash.txt 生成 scripts/api_confuse/api_map.dart
    2. 更换模版工程所有xcode id 

## 复制到现有项目注意项


#### 静态文件资源统一处理
打包脚本会把assets子目录下所有文件资源打平到assets根目录，并做名字混淆。


## Tools 目录脚本说明

| 分类 | 脚本 | 作用 |
|------|------|------|
| **项目管理** | `init_project.sh` | 项目初始化，生成 API 映射、更换 Xcode ID |
| | `new.sh` | 以当前项目为模板创建新项目 |
| **混淆** | `all_confuse.sh` | 执行完整代码混淆 |
| | `clean_confuse.sh` | 清除混淆代码 |
| | `map_key.sh` | 生成 API 混淆映射文件 |
| **构建** | `before_build.sh` | 打包前预处理 |
| | `after_build.sh` | 打包后清理处理 |
| **上传** | `upload.sh` | 上传 IPA 到蒲公英平台 |
| **iOS** | `add_ios_permissions.sh` | 添加 iOS 权限描述到 Info.plist |
| | `impeller_toggle.sh` | 切换 Impeller 渲染引擎 |
| | `generate_export_plist.dart` | 生成 iOS 导出配置文件 |
| | `_ios_template/track.dart` | 生成 iOS 隐私追踪代码 |
| | `_argo_size/xcode_id_change.dart` | 批量替换 Xcode 工程 ID |
| **图片** | `a_image.sh` | A 面图片资源处理 |
| | `_image_tools/a_asset.sh` | 资源文件单一化、格式转换、压缩 |
| | `_image_tools/png2jpg.sh` | PNG 转 JPG |
| | `_image_tools/zip_image.sh` | 图片无损压缩 |
| | `_image_tools/launch_image.sh` | 启动页图片处理 |
| **工作流** | `remove_test_env.sh` | 移除测试环境相关代码 |
| | `workflow/` | 合并分支、更新 gen_a 等工作流脚本 |
| **工具** | `check_unused.sh` | 检查未使用的依赖库 |

**子目录说明：**
- `_argo_size/` - iOS Xcode 工程工具
- `_ios_template/` - iOS 模板代码生成
- `_image_tools/` - 图片处理工具集
- `_upload/` - 上传工具
- `_new/` - 新项目创建工具
- `workflow/` - 工作流脚本
- `util/` - 通用工具函数

## 自定义混淆文件
在需要插入混淆代码和混淆调用的类中，添加定义一个特殊方法，名称从以下清单中随机挑选一个，并在适当的位置调用这个自定义的方法；建议再在执行不频繁、不常见的地方调用该方法，比如很难出现的报错路径、onClose等。

**混淆添加侦测方法清单：**

- onConfuseInsert
- onInsertConfuse
- onConfuseMake
- onMakeConfuse
- doShuffleActions
- shuffleDoActions
- makeShuffleActions
- shuffleMakeActions



[项目工程配置&打包说明]: https://nx8jquavdy0.feishu.cn/wiki/CGmJwDlvLigcL7kK1BHcKi20n7B
[A面开发说明]: https://nx8jquavdy0.feishu.cn/wiki/Dc5Mw2ECIidpsHkLAaaczjuBnIe
[ios权限说明]: https://nx8jquavdy0.feishu.cn/wiki/XNkMwnntBiojR5k5TTMcwfyNn3b#doxcnBZEBeDwvHoM6QJseOSCeDJ
