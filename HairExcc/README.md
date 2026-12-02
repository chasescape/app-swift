# 百搭发型 · UIKit 原型实现

首次运行先在项目目录执行 `pod install`，再用 Xcode 打开 `BaiDaHair.xcworkspace`，选择 BaiDaHair scheme 后运行。界面使用 Swift、UIKit 和 SnapKit 5.7.1，无 WebView 或 SwiftUI 页面。

## 参考与实现范围

流程参考用户提供的 `http://127.0.0.1:8080/review.html`（v0.5），视觉沿用 Figma 百搭发型的薄荷青色、图片、字样、色板、圆角和悬浮底栏。原型网页的 56 个状态截图保存在 `DesignReference/Prototype/`，当前流程源文件也在该目录。

已接通：

- 首页横幅、分类筛选、收藏、本机收藏持久化。
- 发型详情，图片与视频制作底部面板；关闭制作面板保留历史缩略图，退出发型详情页才清空历史照片。独立换色等选项页返回时也清理。未用于作品或任务的临时照片文件一并删除。
- 系统 PHPicker 相册选图，本地历史照片选择和长按删除；取消选图保留原选择。
- 试刘海瀑布流款式列表、长头发轻度/深度延长卡片、独立换色和结果继续换色；大尺寸色板及横向滚动。
- 制作中、失败返回并保留输入、状态不明时查询已有任务；离开制作页后完成的任务保留在作品中。
- 图片结果、按住看原图、换款复用原图、继续换色、对比、发型卡和视频制作。
- 作品按功能筛选、管理选择、删除确认、收藏列表、空状态。
- 选择 2–3 张已完成图片对比；不足两张禁用操作，超过三张保留已有选择。相同原图显示示例分析，不同来源仍能并排查看和导出。
- 发型卡加载、生成失败重试、编号联动、位置添加、标注编辑/删除确认、沟通信息与染烫偏好编辑。
- 完整对比报告和发型卡独立排版导出，包含屏幕下方内容，输出不带编辑控件；PhotoKit 保存及系统分享。
- 本地 MP4 演示预览、AVPlayer 播放、视频相册保存和系统分享。
- 设置、权益/恢复购买的未接入反馈；Debug 下提供示例和失败场景开关。

## 演示与真实能力

照片读取、文件保存、历史照片、收藏、作品管理、图文导出、系统分享、MP4 编码和播放是原生实现。

AI 换发型、染色、动作生成、差异分析与自动剪发标注没有后端接口，当前均为明确标注的示例流程。MP4 是示例图片的本地动态预览，并非 AI 生成人物动作。不会上传个人照片、扣费或伪造购买成功。会员商品、价格、帮助/联系方式和协议正式内容仍需提供。

首次运行的作品库为空。Debug 构建中可在「设置 → 原型演示设置 → 载入示例照片与作品」体验完整流程。相册选图使用 PHPicker，不请求全量相册读取权限；用户主动保存时才请求添加权限。

## 适配约束

`UIAdapter` 使用 Figma 实际设备尺寸 **390 × 844**；首页的 1065 为长内容高度，不参与设备高度缩放。

- `w()` 缩放水平边距、网格列宽与水平间距。
- `h()` 按完整宿主窗口扣除 Safe Area 后的可用高度 / 766 缩放垂直间距；底部面板不以自身高度再次压缩字体。
- `s()` 为字体、图标、圆角使用统一比例。照片与插画使用单一比例，保持原图形状和设计裁切。
- UIFontMetrics 支持动态字体。顶部和底部操作锚定 Safe Area，长内容通过 UIScrollView 展示。
- 根据当前窗口尺寸布局，避免使用 UIScreen.main。小屏保留底部操作并允许滚动。

## 代码入口

- `HairRootController.swift`：发型/作品同层横向分页、固定共享底栏与页面状态保留。
- `ViewController.swift`、`HairPreviewController.swift`：首页和详情。
- `HairCreationController.swift`：选图、历史照片、选色、选项与制作面板。
- `HairLibraryController.swift`：款式库、作品、收藏与设置。
- `HairResultController.swift`：任务状态、结果、保存和分享。
- `HairComparisonController.swift`：选择结果的分析与完整报告。
- `HairCardController.swift`：标注、沟通信息、偏好和完整卡片。
- `HairStore.swift`：原图来源、草稿、任务、作品、本地持久化和演示逻辑。
- `HairDemoVideo.swift`：本地 MP4 预览编码。
- `UIAdapter.swift`、`FlowUI.swift`、`HairFloatingTabs.swift`：尺寸、原生公共控件与导航。

## 验证

构建及界面核对记录见 `design-qa.md`。测试截图与完整导出样本位于 `DesignReference/Verification/`。

Debug 启动参数 `-hair-demo` 可载入示例；`-hair-screen works|compare|card|color|bangs|video` 可直达验证页面。`-hair-export-check` 仅在 Debug 记录最后一次完整图文导出到测试应用的 Documents，Release 不包含这些入口。


## TTRouSDK 原生接入

本地 SDK 位于 `LocalLib/HaiCCBbaseSDK`，通过 CocoaPods 引用；SnapKit 继续使用 Swift Package Manager。SDK 的演示页面没有加入产品，现有页面布局和图片资源保持不变。

启动后由 `HairSDKService` 初始化一次，接收 Scene 的 URL Scheme / Universal Link 回调，连接现有 VIP、恢复购买和联系入口。购买价格读取 App Store 的本地化商品价格；支付完成后等待 SDK 的交易验证回调，再更新权益。恢复失败不会伪装成成功。原型生成任务仍为本地演示，没有接入 AI 生成服务，也没有对演示制作添加真实扣费。

配置集中在 `BaiDaHair/SDKConfiguration.plist`，Debug 和 Release 分开。两套 `Enabled` 默认均为 false，不使用 SDK 附件的示例产品号。启用前填写对应的产品号、HTTPS 接口域名、匹配的 Bundle ID、Bugly App ID、商品组名和正式协议链接。Release 要求 Bugly App ID；Debug 中可以为空。商品组默认名为 `defaultGroup`，实际名称由后台配置确认。

当前 SDK 在 Debug 初始化前强制检查全局 `NSAllowsArbitraryLoads=true`，即使业务域名使用 HTTPS。主工程没有默认关闭 ATS；未满足这项条件时会记录配置原因并保留正常页面，不调用 SDK、不会触发其 fatalError。联调前应由 SDK 提供方取消该全局要求，或明确确认相应的 Debug 网络配置。

当前工程尚未配置正式 URL Scheme / Associated Domains，需由产品正式域名和 App ID 决定；回调转发代码已接入。正式购买与服务端联调仍需要 App Store 商品和后台产品参数，不能仅靠编译验证。
