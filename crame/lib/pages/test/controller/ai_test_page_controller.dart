import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/guide_entry/page/entry_init_page.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/pages/test/model/test_menu_item.dart';
import 'package:ttfluttersdk/util/msg/msg.dart';
import 'package:ttfluttersdk/util/store1/service/route_service.dart';

class AITestPageController extends GetxController {
  AITestPageController();

  /// 测试菜单项数据源
  final List<TestMenuItem> menuItems = [
    const TestMenuItem(title: '引导页面', type: TestMenuItemType.entryInit),
    const TestMenuItem(title: '订阅页', type: TestMenuItemType.subPage),
    const TestMenuItem(title: '付费页', type: TestMenuItemType.payPage),
    const TestMenuItem(title: '其他', type: TestMenuItemType.other),
    const TestMenuItem(title: '我的页面', type: TestMenuItemType.msgAreaEditor),
  ];

  var allMessage = ''.obs;
  var devIDController = TextEditingController();

  @override
  void onInit() async{
    super.onInit();
    print("TestPageController onInit");
    devIDController.text = await Msg.getDevID();

    allMessage.value = """
      会员有效期至：${Msg.getVipDeadLine()}
      会员是否开通：${Msg.getIsVip()}
      设备号：${await Msg.getDevID()}
      沙盒阶段：${Msg.getSandboxPhase()}
      域名：${MLConfig.vowMothereseNonperformance} -- 产品号：${MLConfig.mlPrdid}
      过审状态：${Msg.getReviewStatus()}
      包名：${RudbeckiahirtaNoodle.rememberTakeabreatherParvenuProspect}
    """;
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// 处理菜单项点击
  Future<void> onMenuItemTap(TestMenuItem item) async {
    switch (item.type) {
      case TestMenuItemType.entryInit:
        onEntryInitPageTap();
        break;
      case TestMenuItemType.subPage:
        await onSubPageTap();
        break;
      case TestMenuItemType.payPage:
        await onPayPageTap();
        break;
      case TestMenuItemType.other:
        RouteService.dingUploadRouteInfo(msg: '其他');

        break;
      case TestMenuItemType.msgAreaEditor:
        await onMsgAreaEditorTap();
        break;
    }
  }

  /// 跳转到引导页面
  void onEntryInitPageTap() {
    Get.to(() => EntryInitPage());
  }

  /// 跳转到订阅页
  Future<void> onSubPageTap() async {
    // final re = await SubTool.toSubPage(
    //   SubTransModel(fromPostion: '测试'),
    // );

    final re = await MLConfig.getBundileIsContainTest();
    print('re: $re');

    // Get.to(() => StartPage());
    // print('订阅页结果: $re');
  }

  /// 跳转到付费页
  Future<void> onPayPageTap() async {
    final re = await SubTool.toPayPage(
      SubTransModel(fromPostion: 'ai_test_page'),
    );
    print('支付页结果: $re');
  }

  /// 跳转到消息区域编辑页
  Future<void> onMsgAreaEditorTap() async {}
}
