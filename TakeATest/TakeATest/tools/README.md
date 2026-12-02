# UIKit Tools

原生 UIKit 打包 / 上传 / 从本仓库复制模版。对应原 Flutter `tools` 里的打包与分发能力，去掉 Dart/Flutter 相关逻辑。

## 目录

```
tools/
  build_util.sh              # 公共函数、读版本号
  archive_ipa.sh             # xcodebuild archive + export
  generate_export_plist.sh   # 生成 ExportOptions.plist
  upload_apphost.sh          # 上传内网 AppHost（原 upload.sh）
  upload_pgyer.sh            # 上传蒲公英
  _upload/pgyer_upload.sh    # 蒲公英官方 API 脚本
  new_project.sh             # 以本工程为模版开新项目
  config.env.example         # 配置模板（复制为 config.env）

build_ios_test.sh            # 测试包一键：打包 + 上传
build_ios_product.sh         # 生产包一键：打包（默认可选手动上传）
```

## 首次配置

```bash
cp tools/config.env.example tools/config.env
```

必填：

- `TEAM_ID`
- `BUNDLE_ID`（默认已是当前工程）
- 上传目标之一：`APPHOST_TOKEN` 或 `PGYER_API_KEY`
- `UPLOAD_TARGET=apphost|pgyer|both|none`

证书：当前工程是 Automatic Signing。留空 `PROVISIONING_PROFILE_*` 即可自动签名导出；若公司要求手动描述文件，再填 profile 名称。

## 常用命令

```bash
# 测试包 + 按 UPLOAD_TARGET 上传
./build_ios_test.sh

# 仅打包不上传
# 在 config.env 设 UPLOAD_TARGET=none 后执行 ./build_ios_test.sh
# 或：
./tools/archive_ipa.sh

# 仅上传已有 IPA
./tools/upload_apphost.sh
./tools/upload_pgyer.sh

# 生产包（app-store export）
./build_ios_product.sh

# 以本仓库为 UIKit 模版开新 App
./tools/new_project.sh MoodKit com.xmiles.moodkit
```

## 和旧 Flutter tools 的对应关系

| 旧（Flutter） | 新（UIKit） |
|---|---|
| `flutter build ipa` | `tools/archive_ipa.sh`（xcodebuild） |
| `tools/generate_export_plist.dart` | `tools/generate_export_plist.sh` |
| `tools/upload.sh`（AppHost） | `tools/upload_apphost.sh` |
| `tools/_upload/pgyer_upload.sh` | 原样保留 |
| `ios/Runner` / `pubspec.yaml` 读版本 | 从 `*.xcodeproj/project.pbxproj` 读 |
| `build/ios/ipa/*.ipa` | `build/ipa/*.ipa` |
| 图片/API 混淆、impeller 等 | **不迁移**（Flutter 专用） |

## 业务代码要不要改？

一般 **不用改** Features / Domain / Services。工具层独立在仓库根目录。

建议保持模版约定：

- 源码目录与 Scheme 同名（当前 `MindLab`）
- 用 `Core` / `CommonUI` / `Domain` / `Services` / `Features` 分层
- 新项目用 `new_project.sh` 复制后再改 BundleID / 业务 Features

若以后要多 Flavor（TestEnv / ProductEnv），再在 Xcode 加 Configuration + `PRODUCT_BUNDLE_IDENTIFIER` 覆盖即可，脚本已支持 `BUNDLE_ID` 注入。
