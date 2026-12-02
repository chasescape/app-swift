# 项目长记忆（索引与正文）

> 由团队维护；本文件位于**项目根目录**。Agent 在 Swift/UIKit 相关任务中应与本文件及项目内 `.cursor/rules` 保持一致，变更时更新对应小节。

## 目录

- [当前进行中](#当前进行中)
- [架构要点](#架构要点)
- [勿动项](#勿动项)
- [下一步](#下一步)
- [项目与术语](#项目与术语)
- [环境与接口](#环境与接口)
- [流程与发布](#流程与发布)

---

## 当前进行中

**分支：** `master`  
**远程：** `https://gitlab.yingzhongshare.com/xiangyun/ios/infinite/iap_blood/healthguardian.git`  
**基线提交：** `45459ff` — add：1.0.0 新增项目

**健康模块（替换原血压 Tab）**

| 项 | 状态 |
|----|------|
| 健康 Tab 替换 `VitalsViewController` | ✅ `HealthHomeViewController`，Tab 文案「健康」 |
| 首页空状态 Figma `1593:48479` | ✅ `renxiang` 整图 + 扫光 + 按钮 |
| 首页非空状态 Figma `1594:49414` | ✅ `renxiang2` + 得分卡 / `xueya_arrow` / `pinggu_zhen` / 趋势 / 历史 |
| 全部历史记录 Figma `1618:53010` | ✅ `HealthAllHistoryViewController`；首页「全部报告」进入 |
| 检测前必读 Figma `1618:52594` | ✅ `HealthGuideViewController`；测量入口；可「下次不再提醒」 |
| 测量中 Figma `1631:53735` | ✅ `HealthMeasuringViewController`；前置预览 + 扫光 + 中途心率（`HealthMeasuringSession` 模拟 6 chunk，待接 Anura） |
| 使用前请了解 Figma `1621:53226` | ✅ `DisclaimerViewController`；启动首屏；banner + 三点说明 +「我已了解」 |
| 数据 | ✅ `HealthScanReport`；测量写入报告+血压；有记录进非空态 |
| 组件拆分 `Features/Health/HealthHomeComponents.swift` | 🔄 已建文件，需确认是否纳入工程与主 VC 复用 |
| 有数据态（最后一次测量 / 历史列表） | ❌ |
| VIP / 订阅页 | ✅ VIP 素材订阅页；启动链 引导→订阅→挽留→主页；prd 测试 `171491` / 正式 `171490` |
| 指标色阶表 | ✅ `HealthMetricBands`（总分评语 + 首页数值着色） |
| TOI 技术原理 Figma `1697:22255` | ✅ `HealthTOIPrincipleViewController`；我的 → 技术原理 |
| 健康报告 Figma `1709:39123` | ✅ `HealthReportViewController`；历史卡片 / 测量完成后进入 |

**Figma**

- 文件：[%E5%81%A5%E5%BA%B7%E5%AE%88%E6%8A%A4%E5%AE%98](https://www.figma.com/design/U6HCISl1APWPXAXF8ysHw9)
- 空状态节点：`1593:48479`

---

## 架构要点

### 产品与技术栈

- **定位**：健康守护官 — iOS 健康记录 / 摄像头脉率估算 App（工程名 `RealtimeHeartNative`）
- **最低系统**：iOS 15.0
- **依赖**：CocoaPods — `SnapKit`、`BDASignalSDK`、本地 Pod `TimeRateBaseSDK`（`LocalLib/TimeRateBaseSDK`）
- **UI 架构**：UIKit + SnapKit；页面内聚在 `Features/*`；**无独立 ViewModel 层**；测量链路用 **Combine**（非 RxSwift）
- **入口**：`@main AppDelegate` + 单 `UIWindow`（无 SceneDelegate）
- **持久化**：`UserDefaults` + `Codable`（`HealthStore` / `StartupStore`）

### 模块职责

| 模块 | 职责 |
|------|------|
| `RealtimeHeartNative/App/` | `AppDelegate`、窗口与启动 |
| `RealtimeHeartNative/Features/` | Tab 页、引导、测量、报告、SharedUI |
| `RealtimeHeartNative/Features/Health/` | 健康模块可复用组件（玻璃卡、指标等） |
| `RealtimeHeartNative/Models/` | `HealthModels`（脉率、血压、血糖、提醒、档案） |
| `RealtimeHeartNative/Services/` | `HealthStore`、`PulseMeasurementService`、`StartupStore`、`CalendarReminderService` |
| `RealtimeHeartNative/Resources/` | Assets、Images、LaunchScreen、Info.plist |
| `LocalLib/TimeRateBaseSDK` | 摄像头脉率 SDK（类名混淆） |

### 启动与 Tab

```
AppDelegate
  └─ StartupFlow.initialController()
       ├─ Disclaimer → Onboarding → RootTabBarController
       └─（已完成引导）RootTabBarController
            ├─ 脉率  HomeViewController
            ├─ 健康  HealthHomeViewController   ← 原血压 Vitals 已替换
            ├─ 提醒  ReminderViewController
            ├─ 放松  RelaxationViewController
            └─ 我的  ProfileViewController
```

- **底部 Tab**：只用自定义 `FloatingTabBar`；系统 `UITabBar` 用 `InvisibleSystemTabBar` 永久压成 0 高（对齐优雅相机）。勿依赖 `hidesBottomBarWhenPushed` 隐藏自定义条——pop 时系统毛玻璃条会动画回来，叠成双 TabBar。二级页显隐走 `AppNavigationController.syncFloatingTabBar`（只改 alpha）。

### 脉率测量链路

```
HealthHome / Home → PulseGuide? → MeasurementViewController
  → PulseMeasurementService → TimeRateBaseSDK
  → HealthStore.save(PulseEstimate) → PulseReport / HealthRecords
```

### 数据策略（HealthStore）

- Keys：`pulse.records` / `pressure.records` / `sugar.records` / `sleep.records` / `calendar.reminders` / `user.profile`
- 约 **30 天**、每类最多 **100 条**
- `CalendarReminderService`：本地通知，**不写**系统日历

---

## 勿动项

### 依赖与目录

- **`Pods/`**：禁止手改；改 `Podfile` 后执行 `pod install`
- **同一库勿重复引入**（当前以 CocoaPods 为准）
- **`BDASignalSDK`**：App 业务代码尚未直接调用；勿擅自加归因/ATT 请求，见 `APP_STORE_SUBMISSION_ZH-CN.md`

### 配置与运行时

- 真机脉率测量需摄像头 + Team / 开发证书；证书配额满时需在 Xcode 弹窗中 Revoke 不用的证书
- 打开工程用 **`RealtimeHeartNative.xcworkspace`**，不是 `.xcodeproj`
- 业务图统一放 `Assets.xcassets`（imageset），用 `UIImage(named: "assetName")`；`Resources/Images/` 仅保留非图片杂项（如 json）
- 健康模块静态图同样走 Images，勿改成临时 Figma CDN URL

### 产品文案 / 合规

- 测量相关 disclaimer 保留「不用于医疗诊断」表述
- 上架材料以 `APP_STORE_SUBMISSION_ZH-CN.md` 为准，变更能力时同步文档

---

## 下一步

### 健康模块

- [ ] 空状态页与 Figma 像素级验收（间距、扫光范围、Tab 文案是否用「血压」或「健康」）
- [ ] `HealthHomeComponents` 纳入 `pbxproj` 并与 `HealthHomeViewController` 收敛复用
- [ ] 有数据态：最后一次测量填值、身心评估仪表、历史列表
- [ ] 「立即测量」是否切到新测量流（人脸/光学）还是沿用指尖 `TimeRateBaseSDK`

### 生产能力（原 README 待移植项）

- [ ] 加密 API / 归因 / 埋点
- [ ] StoreKit 2 商品组、收据校验、会员权益态
- [ ] EventKit 日历同步（当前仅本地通知）
- [ ] 订阅页视觉与 Lottie/视频资源

### 工程

- [ ] `pod install` 保持 workspace 可用；确认新 Swift 文件均在 Target Sources 中
- [ ] 清理未使用的旧血压页入口引用（`VitalsViewController` 可暂留文件，勿再挂 Tab）

---

## 项目与术语

| 术语 | 含义 |
|------|------|
| **健康守护官** | App 展示名 |
| **RealtimeHeartNative** | Xcode 工程 / Target 名 |
| **健康模块** | 原血压 Tab 位；首页含测量 Hero + 最后一次测量 + 历史 |
| **TimeRateBaseSDK** | 本地摄像头脉率估算 SDK |
| **TOI** | 设计稿文案「血谱光学成像技术专利」 |
| **空状态** | 无测量记录时的首页（Figma `1593:48479`） |

**开发分支：** `master`

---

## 环境与接口

| 项 | 说明 |
|----|------|
| GitLab | `xiangyun/ios/infinite/iap_blood/healthguardian` |
| 本地打开 | `pod install` → `RealtimeHeartNative.xcworkspace` |
| 最低 iOS | 15.0 |
| 后端 / IAP | 尚未接入独立 Network / StoreKit 业务层 |

**相关文档**

| 文档 | 说明 |
|------|------|
| [README.md](./README.md) | GitLab 模板 README（待替换为真实说明） |
| [APP_STORE_SUBMISSION_ZH-CN.md](./APP_STORE_SUBMISSION_ZH-CN.md) | 上架与隐私/ATT/BDASignal 说明 |
| [Podfile](./Podfile) | 依赖声明 |

---

## 流程与发布

### 日常联调

1. `pod install`
2. 打开 `RealtimeHeartNative.xcworkspace`
3. 选择 Development Team；脉率相关功能用**真机**
4. 健康 Tab 验收空状态与扫光动画

### 内测打包（对齐 DailyCameraNew）

工程根目录 `package.py`：`pod install` → `xcodebuild archive`（Scheme `RealtimeHeartNative`）→ **development** 导出 IPA → 可选蒲公英 / 钉钉。

```bash
python3 package.py
```

蒲公英 API Key、钉钉 Webhook 默认与 **DailyCameraNew** `package.py` 一致；可用环境变量覆盖。

产物：`build/<AppName>_V<version>_Build<n>_<时间戳>.ipa`。Team 默认 `BQP79U9YF4`（可用 `IOS_DEVELOPMENT_TEAM` 覆盖）。

### 协作约定

- 涉及业务背景、Tab 结构、测量链路：**先读本文件再改**
- 对话中形成新共识（架构/勿动/环境）：**同步更新本文件对应小节**
- 仅用户明确要求时 git commit
- 设计还原优先 Figma MCP `get_design_context`，静态资源下载到 `Resources/Images`，禁止长期依赖临时 asset URL
