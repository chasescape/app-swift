# ttfluttersdk

Flutter + GetX 架构示例，包含底部 TabBar 和首页轮播。

## 目录结构（核心）
- `lib/main.dart`：应用入口，配置 `GetMaterialApp`、路由与全局初始化。
- `lib/route/route_name.dart`：路由常量。
- `lib/route/route_pages.dart`：路由与对应绑定。
- `lib/pages/tab_main/`：底部 Tab 容器（3 个 Tab）。
  - `binding/tab_main_binding.dart`
  - `controller/tab_main_controller.dart`
  - `page/tab_main_page.dart`
- `lib/pages/home/`：首页模块（轮播、快捷入口、推荐列表占位）。
  - `binding/home_binding.dart`
  - `controller/home_controller.dart`
  - `model/home_banner.dart`
  - `page/home_page.dart`
- `lib/pages/guide_entry/`：示例启动页（保留）。

## 功能
- 底部 3 Tab：照片（首页）、模板、我的（后两个暂为空占位）。
- 首页：顶部轮播带指示器、主按钮区、功能入口、推荐列表占位。
- 资源占位：按需可替换为实际图片，当前使用渐变色块与图标。

## 运行
```bash
flutter pub get
flutter run
```

## 资源
- 资源目录：`assets/images/`（可在此放置后续的 icon/banner，pubspec 已声明）。

## 设计与约束
- 使用 GetX 进行路由与依赖注入，首页和 Tab 均按 MVVM（Controller + View）拆分。
- UI 颜色与布局参考 Figma 提供的效果，无法获取的图片使用色块占位，后续可直接替换。



## 配置信息
133025  测试是com.contam.test.advoca  com.contam.advoca

滤镜美颜试唇色 接口文档
https://testhuyitool.jidiandian.cn/tool-ai-service/doc.html#/default/%E4%BA%BA%E8%84%B8%E7%9B%B8%E5%85%B3-%E5%8A%A0%E5%AF%86v2/beautifyPicUsingPOST



擦除：
https://testhuyitool.jidiandian.cn/tool-wallpaper-service/doc.html#/default/AI%E4%BA%BA%E5%83%8F%E5%90%88%E6%88%90%E6%8E%A5%E5%8F%A3/imgEraseUsingPOST_2

抠图：
https://testhuyitool.jidiandian.cn/tool-wallpaper-service/doc.html#/default/AI%E4%BA%BA%E5%83%8F%E5%90%88%E6%88%90%E6%8E%A5%E5%8F%A3/imgMattingUsingPOST_2


埋点文档：
https://xmiles03.feishu.cn/sheets/MyJws3pTbhXZnXtT8k7cVbBfnPc?sheet=c1Gnyk