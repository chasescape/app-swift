import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/guide_entry/controller/ml_copy_controller.dart';
import 'package:ttfluttersdk/pages/home/page/home_page.dart';
import 'package:flutter/material.dart';
import 'package:ttfluttersdk/pages/mine/page/mine_person_page.dart';
import 'package:ttfluttersdk/pages/mine/bind/home_person_bind.dart';
import 'package:ttfluttersdk/pages/module/page/module_page.dart';
import 'package:ttfluttersdk/pages/module_detail/service/module_detail_service.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/my_good_score_dialog.dart';

class TabMainController extends GetxController {
  final RxInt currentIndex = 0.obs;
  late final PageController pageController;

  // 嵌套导航的 key，用于区分不同 Tab 的导航栈
  static const int nestedNavKey = 1;

  // 获取当前 Tab 对应的路由名称
  String get currentTabRoute {
    switch (currentIndex.value) {
      case 0:
        return RouteName.homePage;
      case 1:
        return RouteName.module;
      case 2:
        return RouteName.minePersonPage;
      default:
        return RouteName.homePage;
    }
  }

  // 使用 Map 存储已创建的页面，实现懒加载
  final Map<int, Widget> _cachedTabs = {};

  // 获取指定索引的页面，懒加载
  Widget getTab(int index) {
    if (!_cachedTabs.containsKey(index)) {
      switch (index) {
        case 0:
         
          _cachedTabs[0] = HomePage();
          break;
        case 1:
          // 模板页面 - 点击时才加载
          _cachedTabs[1] = ModulePage();
          break;
        case 2:
          // 我的页面 - 点击时才加载，同时进行绑定
          HomePersonBind().dependencies();
          _cachedTabs[2] = MinePersonPage();
          break;
        default:
          _cachedTabs[index] = const SizedBox();
      }
    }
    return _cachedTabs[index]!;
  }

  @override
  void onInit() {
    super.onInit();
    // 同步初始化，避免 build 时 LateInitializationError
    pageController = PageController(initialPage: isShowTabFlag ? 1 : 0);
    currentIndex.value = isShowTabFlag ? 1 : 0;
    getTab(0);
    // 异步获取 tab 配置，再决定是否跳到模板页
    // ModuleDetailService().getTabInfo().then((tabInfoResult) {
    //   print('tabInfoResult: $tabInfoResult');
    //   if (tabInfoResult) {
    //     pageController.jumpToPage(1);
    //     currentIndex.value = 1;
    //     getTab(1);
    //   }
    // });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = Get.context;
      if (context != null) {
        showmyGoohwcoreScoreDialog(context);
      }
    });
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void switchTab(int index) {
    if (currentIndex.value == index) return;
    
    currentIndex.value = index;
    // 切换到某个 tab 时，如果还没创建则创建它
    getTab(index);
    // 使用 PageController 切换页面
    pageController.jumpToPage(index);
  }

  // PageView 页面切换回调
  void onPageChanged(int index) {
    if (currentIndex.value != index) {
      currentIndex.value = index;
      // 切换到某个 tab 时，如果还没创建则创建它
      getTab(index);
    }
  }
}


