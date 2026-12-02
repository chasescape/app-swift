import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:ttfluttersdk/pages/history_record/page/history_record.dart';
import 'package:ttfluttersdk/pages/mine/model/mine_person_model.dart';
import 'package:ttfluttersdk/pages/mine/tool/web_tool.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/pages/test/page/ai_test_page.dart';
import 'package:ttfluttersdk/route/route_name.dart';

class MinePersonPageController extends GetxController {
  late final ScrollController scrollController;

  final List<MinePersonModel> minePersonList =
      MinePersonModel.getMinePersonList();

  var version = '1.0.0'.obs;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    getVersion();
  }

  /// 获取当前应用版本号（iOS 为 CFBundleShortVersionString）
  void getVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    print('packageInfo-verison: ${packageInfo.version}');
    version.value = packageInfo.version;
  }

  @override
  void onReady() {
    scrollController.addListener(() {
      // if (scrollController.position.pixels == 0) {
      //   Get.back();
      // }
    });
    super.onReady();
  }

  void onMinePersonItemTap(int index) async {
    if (index < 0 || index >= minePersonList.length) {
      return;
    }

    final item = minePersonList[index];

    // 根据标题判断跳转
    switch (item.title) {
      case '用户协议':
      case '隐私政策':
      case '退款指引':
        // 跳转到 WebView 页面
        Get.toNamed(
          RouteName.mineWebViewPage,
          arguments: {
            'title': item.title,
            'url': item.url.isNotEmpty ? item.url : 'https://www.baidu.com',
            'isLocalAsset': item.title == '退款指引',
          },
        );
        break;
      case '联系客服':
        WebTool.toCustomer();
        break;

      case '制作记录':
        // 制作记录功能，暂时不处理
        print('制作记录功能待实现');
        Get.to(() => HistoryRecord());

        break;
      case '使用说明':
        // 使用说明功能，暂时不处理
        print('使用说明功能待实现');
        WebTool.toUseNote();
        break;
      default:
        print('未知功能: ${item.title}');
    }
  }

  void oepnVip() async {
    print('oepnVip');

    SubTool.toPayPage(SubTransModel(fromPostion: '设置页VIP卡片'));
  }

  var count = 0;
  void onTestPage() {
    count += 1;

    if (count == 10) {
      Get.to(() => AITestPage());
      count = 0;
    }
  }

  @override
  void onClose() {
    super.onClose();
    scrollController.dispose();
  }
}
