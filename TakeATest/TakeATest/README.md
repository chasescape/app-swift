# MindLab

MindLab 是一款 iOS 心理探索与脑力训练应用，包含心理内容、思维小游戏、历史记录和个人页面。

## 工程

- Xcode 工程：`MindLab.xcodeproj`
- 应用源码与资源：`MindLab/`
- Bundle ID：`com.yingzhongshare.mindlab`
- iOS Deployment Target：26.1
- 依赖：SnapKit（由 Xcode 的 Swift Package Manager 解析）

用 Xcode 打开仓库根目录的 `MindLab.xcodeproj`，选择 `MindLab` scheme 运行。模拟器构建命令：

```sh
xcodebuild -project MindLab.xcodeproj -scheme MindLab -sdk iphonesimulator -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

打包脚本位于仓库根目录；可参考 `tools/config.env.example` 配置本机的 `tools/config.env`。本机配置、证书和构建产物不提交到仓库。
