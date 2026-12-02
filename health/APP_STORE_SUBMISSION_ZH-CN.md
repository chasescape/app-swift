# 健康守护官 · iOS App Store 提审资料

准备日期：2026-09-18  
适用版本：1.0.0（Build 1）  
工程：`native-ios/RealtimeHeartNative.xcworkspace`

> 状态：可开始准备 App Store Connect 元数据，但**不建议立即提交**。请先完成本文“提交前阻断项”中的隐私与健康测量核验。

## 一、从工程确认的应用信息

| 项目 | 当前值 / 建议值 |
| --- | --- |
| App 名称 | 健康守护官 |
| Bundle ID | `com.enlist.test.deficie.native`；**提审前改为正式、归属于开发者账号的 Bundle ID**，例如 `com.<company>.healthguardian`。App Store Connect 创建记录后不可更改。 |
| 版本号 / 构建号 | 1.0.0 / 1 |
| 最低系统版本 | iOS 15.0 |
| 设备 | iPhone（`TARGETED_DEVICE_FAMILY = 1`） |
| 默认语言 | 简体中文（zh-CN） |
| 图标 | 已配置 1024 × 1024 App Icon |
| 主分类（建议） | 健康健美（Health & Fitness） |
| 次分类（可选） | 医疗（Medical）；若不具备医疗器械/医疗服务资质，建议只选“健康健美”并避免医疗诊断表述。 |
| 定价（建议） | 免费；当前工程未接入 App 内购买。 |

## 二、可直接填写的中文元数据

### 副标题（不超过 30 个字符）

`心率测量与健康记录`

### 推广文本（不超过 170 个字符）

`记录心率、血压、血糖与睡眠，设置日常健康提醒；通过呼吸练习、白噪音和雨声，帮助建立更从容的健康管理习惯。`

### 关键词（100 bytes 以内）

`心率,HRV,血压,血糖,睡眠,呼吸,白噪音,健康提醒`

### 描述

健康守护官是一款面向日常健康管理的工具，帮助你更清晰地回顾自己的身体指标与生活习惯。

主要功能：

- 心率与 HRV 测量：按引导完成测量，查看历史报告与近七天趋势。
- 健康记录：手动记录血压、血糖及测量时间，按周查看变化。
- 睡眠记录：记录入睡和醒来时间，回顾作息情况。
- 健康备忘录：为测量心率、血压、血糖或服药设置本地提醒。
- 呼吸与放松：提供引导式呼吸练习、白噪音和雨声，帮助放松身心。
- 健康档案：本地保存身高、体重和健康习惯，用于生成个人健康提示。

重要提示：本应用提供的心率、HRV、趋势与健康提示仅供日常健康参考，不用于疾病诊断、治疗或医疗决策。血压和血糖数据由用户手动录入，并非由手机传感器测量。如有身体不适或数据异常，请及时咨询医生。

### 版权

`© 2026 [开发者主体全称]。保留所有权利。`

将方括号内容替换为 Apple Developer Program 中的公司/个人主体名称。

## 三、截图与预览素材清单

App Store Connect 需要上传 1–10 张 iPhone 截图。建议以最新 iPhone 6.9 英寸机型截图作为主尺寸，并在 Media Manager 中检查是否需要补充其他尺寸。截图必须来自真实 App UI，不能显示未授权品牌、隐私数据或“医疗诊断”承诺。

建议按以下顺序制作 6 张截图：

1. 首页：心率与 HRV 概览、测量报告入口。
2. 心率测量：手指覆盖摄像头的测量引导界面。
3. 测量报告：心率、HRV 与“仅供日常健康参考”提示。
4. 健康记录：血压/血糖的**手动记录**与趋势页面。
5. 健康备忘录：测量和服药的本地提醒。
6. 呼吸与放松：引导式呼吸、白噪音、雨声与睡眠记录。

首图优先展示“心率与健康记录”，不要把“血压/血糖”表述为手机直接测得。Apple 支持每个本地化最多 10 张截图，且 App Preview 为可选。[截图规范](https://developer.apple.com/help/app-store-connect/manage-app-information/upload-app-previews-and-screenshots)

## 四、App Review Information（可直接粘贴）

### 登录

`不需要登录。`

### 审核备注（英文，建议填写）

```text
No account or sign-in is required.

The app provides wellness tracking and relaxation features. Heart rate and HRV measurement requires the camera permission and is initiated from the Heart Rate tab by tapping “开始心率测量”. The user should cover the rear camera and flash as instructed.

Blood pressure and blood glucose are manual-entry records only. The app does not claim to measure blood pressure, blood glucose, blood oxygen, body temperature, or diagnose/treat any condition using iPhone sensors.

All health records and profile data are stored locally on the device. Reminders use local notifications only. The app includes visible in-app notices that results are for daily wellness reference and are not medical diagnosis or treatment.

Privacy policy: [replace with the final public privacy policy URL]
```

### 审核联系人

以下三项由开发者主体填写，需保持在审核期内可联系：

- 姓名：`[审核联系人姓名]`
- 邮箱：`[审核联系人邮箱]`
- 电话：`+[国家/地区码][号码]`

Apple 要求提供审核联系人；若 App 需要登录，还需提供长期有效的测试账号。[App Review 信息说明](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information)

## 五、App Privacy 填写建议

### 已从工程确认的本地数据

以下数据由 `HealthStore` 保存在设备本地 `UserDefaults`：

- 心率、HRV、压力/精力/焦虑指数及测量时间。
- 用户手动录入的血压、血糖、睡眠记录。
- 性别、出生年份、身高、体重、吸烟史、是否服用降压药。
- 提醒标题、时间与备注。

若这些数据**只在设备上处理且不传出设备**，通常不构成 Apple App Privacy 表中的“收集”。但必须以最终二进制、服务端行为和所有 SDK 实际行为为准。

### 必须确认的第三方 SDK 风险

当前 Podfile 包含 `BDASignalSDK 1.0.6`。工程 App 代码中未发现对其的直接调用，但 SDK 源码包含：

- 向 `analytics.oceanengine.com` 发起归因/事件上报；
- 读取 IDFV；
- 支持读取 IDFA（默认开关需向 SDK 供应商确认）；
- 读取设备、网络与环境相关信息。

因此，在提交前请在以下两条中二选一并留存证据：

1. **不使用归因/广告能力**：从 Podfile 和工程中移除 `BDASignalSDK`，重新 `pod install`、构建，并确认无任何相关网络请求；或
2. **保留并启用 SDK**：向 SDK 供应商索取最新版隐私说明、收集字段、用途、保留期限、共享对象及 ATT/IDFA 启用条件，并据此在 App Privacy 中申报“标识符/使用数据/诊断数据”等实际数据类型与用途。若数据用于跨 App 或网站跟踪，必须按 Apple 要求走 ATT 并在隐私标签中声明 Tracking。

请勿在未完成上述确认前选择“此 App 不收集数据”。Apple 要求隐私申报覆盖开发者及第三方合作方的数据处理；iOS App 还必须提供公开的隐私政策 URL。[App Privacy 要求](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy)

### 隐私政策 URL

当前 App 内“隐私协议”链接为：

`https://docs.qq.com/doc/DY0RJVFZ0ZndFUFBq`

提审前确认该 URL：无需登录、在中国大陆与海外审核网络均可访问、内容与最终 SDK 行为一致。更建议使用开发者自有 HTTPS 域名。

隐私政策至少应说明：收集哪些数据、收集方式和用途、第三方 SDK、保存期限、如何撤回同意/请求删除数据。Apple 要求 App Store Connect 和 App 内均可轻易访问隐私政策。[审核指南 5.1.1](https://developer.apple.com/cn/app-store/review/guidelines/)

### 权限说明核对

| 权限/能力 | 当前状态 | 提审动作 |
| --- | --- | --- |
| 相机 | 用于心率测量；已有用途说明 | 保留。截图和审核备注说明“后置摄像头与闪光灯，用户主动开始”。 |
| 通知 | 用于本地健康备忘录 | 保留。无需 App Store Connect 额外披露为远程推送。 |
| 日历 | Info.plist 有日历用途说明，但现代码只使用本地通知，没有 EventKit 调用 | 建议删除两条日历用途说明，避免无实际功能的权限描述。 |
| App Tracking Transparency | Info.plist 有跟踪用途说明，App 代码未请求 ATT | 仅在 `BDASignalSDK` 确认实际使用 IDFA/跨 App 跟踪时保留并实现 ATT；否则删除该用途说明并移除 SDK。 |
| 后台音频 | 白噪音/雨声播放 | 保留；确保用户开始播放后才进入后台音频状态。 |

## 六、健康功能审核重点（阻断项）

Apple 对可能用于诊断/治疗或可能提供不准确健康数据的 App 审核更严格。对于健康测量准确度，必须披露数据与方法；不能宣称仅凭 iPhone 传感器测得血压、血糖、血氧或体温。[审核指南 1.4.1](https://developer.apple.com/cn/app-store/review/guidelines/)

提交前必须完成：

- [ ] 向 `TimeRateBaseSDK` 供应商取得心率/HRV 的算法说明、适用范围、已知限制与准确性验证材料。
- [ ] 审核所有 UI、截图、描述、广告文案，避免“诊断、治疗、医疗级、精准、预防疾病、检测血压/血糖”等表述，除非能提供监管批准与验证文件。
- [ ] 保留并确保测量报告、首页、引导页都可见“仅供日常健康参考，不作为医疗诊断依据；如有不适请咨询医生”。
- [ ] 在审核备注中明确：血压和血糖为用户手动输入，App 不用手机传感器测量二者。
- [ ] 如对心率/HRV 做准确率声明，随审核提交 SDK 供应商资料或验证材料链接；若没有材料，删除准确率承诺，仅使用“日常参考”。

## 七、App Store Connect 填写与提交清单

- [ ] Apple Developer Program 团队已签署最新协议，税务/银行信息（若涉及收费）已完成。
- [ ] 使用正式 Bundle ID 创建 App 记录；不要使用当前带 `test` 的 Bundle ID。
- [ ] 填写名称、副标题、分类、版权、支持 URL、隐私政策 URL、年龄分级问卷。
- [ ] 填写上方描述、关键词和审核备注。
- [ ] 上传 1–10 张真实 iPhone 截图。
- [ ] 完成 App Privacy（以最终 SDK 结果为准）。
- [ ] Archive Release 构建并上传；版本号 `1.0.0` 与构建号递增。
- [ ] 在 TestFlight 真机测试：首次启动、相机授权、心率测量、本地通知、音频切换、后台音频、隐私协议链接、启动页和 App Icon。
- [ ] 选择构建、填写 Export Compliance（仅使用系统 HTTPS/标准加密且无自研加密时通常按实际情况回答），再提交审核。

App Store Connect 对描述、关键词、截图、支持 URL 和审核信息的当前字段说明见：[Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information)。
