# 百搭发型 · UIKit 原型实现

首次运行先在项目目录执行 `pod install`，再用 Xcode 打开 `BaiDaHair.xcworkspace`，选择 BaiDaHair scheme 后运行。界面使用 Swift、UIKit 和 SnapKit 5.7.1，无 WebView 或 SwiftUI 页面。

## 本次更新（2026-12-01）

- 收藏仅显示实际收藏的后台模板，保存模板信息并在重启后恢复；清理旧版演示收藏，收藏空状态文字居中。
- 首页及作品页切换胶囊标签保留滚动位置，作品标签栏复用不重建，重复点击当前标签不刷新。
- 接入发型分类、模板分页、Banner、图片生成及发型对比分析；“换一款”复用原照片并读取后台分类和模板。
- 接入会员商品、购买和恢复流程；引导后订阅页可直接购买，关闭进入首页，不重复跳转付费页。
- 视频动作从后台读取，固定 `videoType=AI_VIDEO_COMMON`；兼容平铺与分组模板数据、空封面使用模特图、时长跟随后台配置。
- 视频按选中 `templateId` 提交并按 `recordId` 查询；保留会员判断，移除前端积分拦截，避免查询失败后自动重复提交。
- 修复已生成视频的 OSS HTTP 地址兼容，以及 `.tmp` 临时文件导致的播放校验误判；下载后先保存 `.mp4`，再校验并写入作品。
- 优化引导滑动、首页骨架屏与分类缓存、原比例瀑布流及详情展示、空作品卡片和空分类滚动体验；正常启动不注入演示作品。
- 补充模板解析、视频状态、视频文件校验和发型分析测试；最新真机 Debug 编译通过。视频文件修复已用真实任务文件验证，更新包后的真机完整播放/保存流程仍需回归。

## 参考与实现范围

流程参考用户提供的 `http://127.0.0.1:8080/review.html`（v0.5），视觉沿用 Figma 百搭发型的薄荷青色、图片、字样、色板、圆角和悬浮底栏。原型网页的 56 个状态截图保存在 `DesignReference/Prototype/`，当前流程源文件也在该目录。

已接通：

- 首页横幅、分类筛选、收藏、本机收藏持久化。

首页 Banner 使用 `/tool-wallpaper-service/api/ai/craft/module/listModuleItem/v2`，请求 `moduleType=1`，读取 `itemDtoList` 中的 `itemCoverImage`。点击类型 1 和 7 按 `itemJumpId` 加载分类；类型 5 使用模板详情 `/tool-wallpaper-service/api/ai/craft/new/enc/template/detail/v2`；类型 2 打开 HTTP/HTTPS 链接。未配置图片时不显示本地占位 Banner。测试配置已验证 Banner 229 下发及点击切换分类 28。

首页快捷功能分类使用模板分类接口 `type=24`，按返回名称映射“试刘海、换发色、长头发”。仅试刘海按返回分类 ID 请求模板分页；换发色打开原有照片/发色色板页，长头发打开原有轻度/深度延长页，两者按所选参数调用图片创作接口，不展示模板列表。当前测试返回 ID 分别为 267、268、269，客户端没有写死这些 ID。发型对比按分类的 `tags` 字段识别 `hair_compare`，使用后台分类名称及可用图标，点击打开本地作品选择页，不请求该分类的模板列表。首页下方模板分类继续使用 `type=6`。

引导结束进入订阅介绍页，使用 `newUserGroup` 的视频和商品，显示 Apple 返回的价格/周期，勾选协议后“继续”直接发起购买，不再切换到套餐页。关闭订阅介绍页即结束引导并进入首页。首页右上角仍直接打开 `defaultGroup` 的独立套餐付费页。
- 发型详情，图片与视频制作底部面板；关闭制作面板保留历史缩略图，退出发型详情页才清空历史照片。独立换色等选项页返回时也清理。未用于作品或任务的临时照片文件一并删除。
- 系统 PHPicker 相册选图，本地历史照片选择和长按删除；取消选图保留原选择。
- 试刘海瀑布流款式列表、长头发轻度/深度延长卡片、独立换色和结果继续换色；大尺寸色板及横向滚动。
- 制作中、失败返回并保留输入、状态不明时查询已有任务；离开制作页后完成的任务保留在作品中。
- 图片结果、按住看原图、换款复用原图、继续换色、对比、发型卡和视频制作。
- 作品按功能筛选、管理选择、删除确认、收藏列表、空状态。
- 首页初次进入及切换分类使用 Banner、分类标签和瀑布流骨架屏，图片加载完成后淡入，不显示连接服务/加载模板文字；开启系统“减弱动态效果”时停用流光和淡入动画。
- 选择 2–3 张已完成图片对比；不足两张禁用操作，超过三张保留已有选择。相同原图通过 `/tool-chat-service/api/deepseek/ai/chatNotStream` 请求 AI 分析，`promptType=HAIR_STYLE_COMPARISON`，按选择顺序传作品图片的 JPEG Base64（长边最多 1280 像素），使用 SDK 验签、加密及解密。读取 `message.content`；三维度 JSON 分节显示，其余文本完整展示，支持失败重试、会话内缓存及报告导出。不同来源仍能并排查看和导出，不自动请求分析。
- 发型卡加载、生成失败重试、编号联动、位置添加、标注编辑/删除确认、沟通信息与染烫偏好编辑。
- 完整对比报告和发型卡独立排版导出，包含屏幕下方内容，输出不带编辑控件；PhotoKit 保存及系统分享。
- 视频动作模板：先请求 `/tool-capability-service/api/mv/v2/template/category`，再按分类 ID 分页请求 `/tool-capability-service/api/mv/v2/template/list`，两者 `videoType` 均固定 `AI_VIDEO_COMMON`。名称、封面及模板 ID 来自后台，无本地动作兜底，支持分类切换、分页、空状态及重试；未选模板禁用制作。真正生成仍使用 `/tool-capability-service/api/mv/v2/generate`，上传当前结果图或选中照片，传 `templateId`、模板 `duration` / `aspectRatio`、`taskType=VIDEO`、`withWatermark=0`，不再发送本地动作提示词。仅做会员判断，不按 `pointStatus` 或 `costPoints` 拦截；后台需保证会员放行且不扣积分。通过 `/tool-capability-service/api/mv/v2/detail` 分页匹配 `recordId`，只认总任务状态和最终视频地址。查询或下载失败保留任务 ID，不自动重新提交。成功下载并校验可播放后持久化作品，支持播放、保存及分享。未完成任务状态仅保留在本次 App 进程内。
- 设置、会员购买及恢复购买；Debug 下支持显式启动参数预览页面。

## 演示与真实能力

视频下载完成后先将系统 `.tmp` 文件移动为正式 `.mp4` 文件，再用 AVFoundation 校验可播放性，成功后写入作品；校验失败只删除本次新增文件并保留服务端任务 ID。使用真实任务 87 的视频验证了有效文件、无效文件清理、已有文件不覆盖三种情况。

视频成功记录返回 `http://xmtool.oss-cn-shanghai.aliyuncs.com/...` 时，客户端保留原始路径及查询串、仅升级为 HTTPS 后下载。该主机的同一视频地址已实测 HTTPS 200；不允许任意 HTTP 主机、不放宽 ATS。测试任务 86 已由查询确认 `SUCCESS`，此前“返回数据不完整”源于 HTTP 地址被旧校验拒绝，并非视频生成失败。

视频时长不做固定枚举限制，按后台模板返回的正数秒数原样提交，兼容 6 秒等配置；仅拒绝零或负数时长，会员判断及其他参数校验保持不变。

视频模板接口兼容线上实际返回的平铺 `data: [template]` 及文档中的分类分组结构；`coverUrl` 为空时使用 `modelUrl` 的首个有效 HTTPS 图片。支持后台 5 秒模板，生成时按模板原始时长提交；模板列表为空不清除分类接口已经下发的模板。已验证测试分类 34 的模板 67（自然微笑）、68（轻转头）显示及选择，未提交生成任务。

照片读取、文件保存、历史照片、收藏、作品管理、图文导出、系统分享、MP4 编码和播放是原生实现。

AI 图片生成、发色/长度调整、视频生成及发型对比分析已接入后端，用户开始制作或对比分析时会上传所选图片。自动剪发标注仍是示例流程。会员通过后台套餐与 Apple StoreKit 购买，不伪造购买成功。帮助/联系方式和协议正式内容仍需提供。

首次运行的作品库为空，普通 Debug 启动不添加演示作品；只有显式传入 `-hair-demo-data` 时才加载设计预览数据。相册选图使用 PHPicker，不请求全量相册读取权限；用户主动保存时才请求添加权限。

## 适配约束

`UIAdapter` 使用 Figma 实际设备尺寸 **390 × 844**；首页的 1065 为长内容高度，不参与设备高度缩放。

- `w()` 缩放水平边距、网格列宽与水平间距。
- `h()` 按完整宿主窗口扣除 Safe Area 后的可用高度 / 766 缩放垂直间距；底部面板不以自身高度再次压缩字体。
- `s()` 为字体、图标、圆角使用统一比例。照片与插画使用单一比例，保持原图形状和设计裁切。
- UIFontMetrics 支持动态字体。顶部和底部操作锚定 Safe Area，长内容通过 UIScrollView 展示。
- 根据当前窗口尺寸布局，避免使用 UIScreen.main。小屏保留底部操作并允许滚动。

## 代码入口

- `Home/`：首页与发型详情。
- `Library/`：款式库与收藏列表。
- `Creation/`：选图、选色、选项及制作面板；`HairCreationViewModel.swift` 管理照片选择与提交规则。
- `Result/`：任务状态与结果页面；`HairResultViewModel.swift` 提供页面数据和状态。
- `Works/`：作品列表；`HairWorksViewModel.swift` 管理筛选与选择状态。
- `Comparison/`、`Card/`：对比报告和发型卡。
- `Components/`：多个页面复用的 UI 控件、布局辅助和尺寸适配。
- 根目录的 `HairStore.swift`、`HairExport.swift`、`HairDemoVideo.swift` 和 SDK 文件：公共数据、导出、视频及 SDK 能力；`HairRootController.swift` 负责主页面导航。

## 验证

构建及界面核对记录见 `design-qa.md`。测试截图与完整导出样本位于 `DesignReference/Verification/`。

Debug 启动参数 `-hair-demo-data` 可载入示例；`-hair-screen works|compare|card|color|bangs|video` 可直达验证页面。`-hair-export-check` 仅在 Debug 记录最后一次完整图文导出到测试应用的 Documents，Release 不包含这些入口。


## TTRouSDK 原生接入

本地 SDK 位于 `LocalLib/HaiCCBbaseSDK`，通过 CocoaPods 引用；SnapKit 继续使用 Swift Package Manager。SDK 的演示页面没有加入产品，现有页面布局和图片资源保持不变。

启动后由 `HairSDKService` 初始化一次，接收 Scene 的 URL Scheme / Universal Link 回调，连接现有 VIP、恢复购买和联系入口。购买价格读取 App Store 的本地化商品价格；支付完成后等待 SDK 的交易验证回调，再更新权益。恢复失败不会伪装成成功。图片和视频制作会提交真实后端任务，按后台权益及积分规则处理。

配置集中在 `BaiDaHair/SDKConfiguration.plist`，Debug 使用测试包 `com.convenpcast.test.degen`、产品号 `133059`，Release 使用正式包 `com.convenpcast.degen`、产品号 `133058`。Debug 的 `APIBaseURL` 和 `BusinessAPIBaseURL` 均为 `https://testhuyitool.jidiandian.cn`，套餐、会员及模板请求均走测试服务完整接口路径，保留 SDK 签名、请求加密和响应解密；Release 网关仍为 `https://app.yingximanman.com`。测试服务不能通过域名根路径转发请求。Debug 已启用，Release 尚未启用；Release 要求填写 Bugly App ID，Debug 中可以为空。商品组默认名为 `defaultGroup`，实际名称由后台配置确认。

当前共享 Scheme `BaiDaHair` 的 Archive 配置为 **Debug**，用于测试包归档，使用现有测试描述文件 `baida`。正式签名尚待用户提供正确文件，不要将当前 Release 签名配置视为可发布配置。

当前 SDK 在 Debug 初始化前强制检查全局 `NSAllowsArbitraryLoads=true`，即使业务域名使用 HTTPS。目前仅 `Info-Debug.plist` 配置此兼容项，Release 未放宽 ATS。后续应由 SDK 提供方取消该全局要求；视频地址兼容不依赖新增 ATS 例外。

当前工程尚未配置正式 URL Scheme / Associated Domains，需由产品正式域名和 App ID 决定；回调转发代码已接入。正式购买与服务端联调仍需要 App Store 商品和后台产品参数，不能仅靠编译验证。

支付服务端通知地址由后台配置：`https://ioscallback.yingximanman.com/commerce_pay_service/service/notifyUrl/iosCallback`。该地址不属于 App 的 URL Scheme，也不是 `APIBaseURL`。

## 用户照片 OSS 上传

`HairPhotoUploadService.upload(_:)` 已接入 `/tool-ai-service/api/oss/getSignUrlCom`。它通过现有 SDK 的签名请求获取 `signUrl`、`contentType`、`sourceOssUrl`，再将本机 JPG 原始字节以 `PUT` 上传到签名地址，并返回与该字节一致的 MD5 和图片 URL。`HairCreationViewModel.uploadSelectedPhoto()` 是制作流程的调用入口。

Debug 已使用本 App 的测试产品参数启用，并完成真实上传及生成联调；真实制作先上传照片，再将返回的 URL 和 MD5 传给生成请求。Release 配置仍未启用，上线前需核对正式产品参数。
