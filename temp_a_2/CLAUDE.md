# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 开发规范

### 语言与沟通
1. 默认情况下，所有回复都必须是中文，而且需要在开头称呼用户为"靓仔看过来："


### App 展示文案规范（强制遵循）
3. App 中所有展示给用户的文案必须使用英文，包括但不限于：
    - 页面标题、导航栏标题
    - 按钮文案
    - 弹窗（Dialog、BottomSheet）的标题、内容、按钮
    - Toast / SnackBar 提示文案
    - 输入框占位符（hint text）
    - 列表为空时的占位文案
    - 加载状态文案（如 "Loading..."）
    - 错误提示文案
    - 菜单项、Tab 标签
    - 权限申请说明文案
    - 设置项标题与描述
- **禁止**: 不得在用户可见的 UI 文案中使用中文，所有面向用户的文本必须是英文
- **例外**: 后台日志（print/debugPrint）、代码注释、变量名不在此约束范围内

### 代码开发原则
4. 复杂需求拆解成小任务，分步实现，每完成一个小任务后再继续
5. 代码实现前后要仔细检查，确保没有遗漏
6. 在已有功能基础上添加新功能时，必须确保：
    - 不影响原有功能
    - 不添加其他功能、代码、逻辑、文件、配置、依赖
7. 遵循架构设计，保持代码风格一致

### 登录页固定套路（强制遵循）
8. 登录页必须遵循以下固定模式，不得偏离：
   - **布局**: 全屏背景图片（无 Logo、标题、副标题等干扰元素）
   - **按钮**: 单个按钮，文案使用 "Let us go" 或 "Explore" 等弱化登录概念的文字（类似启动页）
   - **交互流程**:
      1. 点击按钮后显示 loading 状态
      2. `Future.delayed(Duration(seconds: 1))` 模拟接口调用
      3. 设置 `Interface().authToken = 'mock_token'` 持久化登录态
      4. 跳转到首页（根据项目路由系统选择：`Get.offAllNamed()` 或 `Navigator.pushAndRemoveUntil()`）
   - **禁止**: 不得添加邮箱/密码输入框、第三方登录按钮、验证码等复杂登录逻辑

### 协议页面实现规范（强制遵循）
9. 协议页面必须使用 `agreement_page` skill 实现，不得自行编写：
   - **调用方式**: 执行 `/agreement_page` skill
   - **URL 配置**: 使用 `AppEnv().h5User`（用户协议）和 `AppEnv().h5Privacy`（隐私政策）
   - **跳转方式**:
     ```dart
     // 用户协议
     AppRoutes.toAgreement('Terms of Service', AppEnv().h5User);
     // 隐私政策
     AppRoutes.toAgreement('Privacy Policy', AppEnv().h5Privacy);
     ```
   - **禁止**: 不得自己实现 WebView 加载逻辑，必须调用 skill

### 意见反馈页面实现规范（强制遵循）
10. 意见反馈页面必须使用 `feedback_page` skill 实现，不得自行编写：
   - **调用方式**: 执行 `/feedback_page` skill
   - **核心功能**:
      - 输入框（支持语音转文字）
      - 语音输入按钮（使用 `speech_to_text` 插件）
      - 提交按钮（模拟提交，显示成功提示后返回）
   - **依赖配置**: `speech_to_text: ^6.6.0` + `permission_handler: ^11.0.0`
   - **权限配置**: iOS 需在 Info.plist 添加 `NSMicrophoneUsageDescription` 和 `NSSpeechRecognitionUsageDescription`
   - **禁止**: 不得自己实现语音识别逻辑，必须调用 skill

### 数据清除规范（强制遵循）
11. 删除账号/清除数据功能必须清除所有用户相关数据，不得遗漏：
   - **持久化数据清除**:
      - SharedPreferences/UserDefaults 中的所有用户数据
      - 本地数据库（如有）
      - 本地缓存文件
      - `Interface().authToken` 登录态
   - **内存数据清除**:
      - 个人资料数据（头像、昵称等）
      - 历史记录列表
      - 金币/余额数据
      - 点赞/收藏等互动数据
   - **清除后操作**: 清除完成后跳转到登录页

### Assets 资源引用规范（强制遵循）
12. 所有 assets 资源调用必须使用 `A.dart` 和 `B.dart` 中定义的变量，严禁硬编码资源路径：
- **A.dart**: 定义项目特定的图片、图标等资源变量（如 `A.assets_temp_a_2_1`）
- **B.dart**: 定义通用基础资源变量
- **禁止**: 不得在代码中直接使用字符串路径如 `'assets/temp_a_2/1.png'`
- **正确示例**: `Image.asset(A.assets_temp_a_2_1)`
- **错误示例**: `Image.asset('assets/temp_a_2/1.png')`


---

## Project Overview

This is a Flutter 3.24.3 template project with A/B side architecture pattern. It serves as a base for new Flutter applications with sophisticated build automation and code obfuscation capabilities.

**Key Pattern**: A-side (current implementation in `lib/temp_a_2/`) and B-side (future implementation in `lib/gen_a/`) development model.

## Required Setup Before Development

### Initial Project Setup

Before any development, the project MUST be initialized:

```bash
./tools/init_project.sh
```

This script:
- Generates `scripts/api_confuse/api_map.dart` from `api_hash.txt`
- Updates all Xcode project IDs
- Prepares the project for builds

### Project Naming (When Using as Template)

When creating a new project from this template, globally search and replace:
- `net.funny.temp.preview` (test environment bundle ID)
- `net.funny.temp.product` (production environment bundle ID)
- `temp_a_2` (project name, lowercase)
- `TempA2` (app display name, PascalCase)

## Build Commands

### Development/Test Builds

```bash
# Android APK (test environment)
./build_android_test.sh

# iOS (test environment)
./build_ios_test.sh
```

### Production Builds

```bash
# Android APK (production)
./build_android_product.sh

# Android AAB (production, for Play Store)
./build_android_product_aab.sh

# iOS (production)
./build_ios_product.sh
```

### Code Obfuscation

The build scripts automatically run obfuscation, but you can run manually:

```bash
# Full obfuscation pipeline
./tools/all_confuse.sh

# Individual steps
dart run scripts/api_confuse/confuse.dart encode      # API endpoint obfuscation
dart run scripts/image_confuse/image_confuse.dart encode  # Image resource obfuscation
dart run scripts/assets.dart confuseAssets            # Asset obfuscation
```

**IMPORTANT**: Build scripts run `git reset --hard` after completion. Always commit changes before building.

## Architecture

### Entry Points

- `lib/main_dev.dart` - Test/development environment entry point
- `lib/main_prod.dart` - Production environment entry point

### Core: Interface Class

The `Interface` class (`lib/temp_a_2/interface.dart`) is the central singleton that manages:
- Environment configuration (test vs production)
- Authentication state
- API endpoint configuration
- Platform-specific initialization

### Environment Management

- `AppEnv` class (`lib/temp_a_2/env/app_env.dart`) provides singleton access to environment-specific configuration
- Supports test and production environments with different API/H5/IM/logging URLs

### A/B Side Pattern

- **A-side** (`lib/temp_a_2/`): Current implementation with core business logic
- **B-side** (`lib/gen_a/`): Placeholder for future features
- Clear separation allows for gradual feature migration

### Build Pipeline

The custom build pipeline (`build.yaml`) orchestrates:
1. Image obfuscation (renames and encodes images)
2. Asset confusion (flattens assets/ subdirectories, renames files)
3. API endpoint obfuscation (maps endpoints to random strings)
4. Class method shuffling
5. Custom method insertion for code confusion

## Static Assets

Assets are organized in `assets/` with project-specific subdirectory (e.g., `assets/temp_a_2/`).

**Build behavior**: All files in `assets/` subdirectories are flattened to the root `assets/` directory and renamed during build.

## Native Configuration

### iOS

- Update bundle identifier in Xcode project
- Configure provisioning certificates
- Privacy tracking configuration required (see README Feishu docs)
- Permissions configured in `ios/Podfile` and `ios/Runner/Info.plist`

### Android

- Signing: Generate `~/.qisi1v1/{product_name}/testenv.jks` and `key.properties`
- Permissions: `android/app/src/main/AndroidManifest.xml`
- Bundle IDs configured in build scripts

## Custom Obfuscation Methods

To add custom obfuscation to a class, define a method with one of these names and call it in an infrequent code path:

```
onConfuseInsert, onInsertConfuse, onConfuseMake, onMakeConfuse,
doShuffleActions, shuffleDoActions, makeShuffleActions, shuffleMakeActions
```

## Build Environment Variables

- `product_name`: Project identifier (default: "temp_a_2")
- `buildEnv`: Build environment (TestEnv or ProdEnv)
- `activate_firebase`: Firebase integration toggle
- `app_bundle_id`: App bundle ID per environment
