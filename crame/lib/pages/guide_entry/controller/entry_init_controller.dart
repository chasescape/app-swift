import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/guide_entry/model/guide_init_model.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/pages/tab_main/page/tab_main_page.dart';
import 'package:ttfluttersdk/pages/tab_main/binding/tab_main_binding.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class EntryInitController extends GetxController {
  List<GuideInitModelData> guideInitModelDataList =
      GuideInitModelData.getGuideInitModelDataList();
  int currentIndex = 0;

  /// 默认第一个引导页面
  var currentGuideInitModelData = Rx<GuideInitModelData>(
    GuideInitModelData(
      backImageName: 'assets/entry/g_back_0.png',
      iconImageName: 'assets/entry/g_icon_0.png',
      videoSourceName: 'assets/control/a_0.mp4',
    ),
  );

  @override
  void onInit() {
    super.onInit();
    print("EntryInitController onInit");

    currentGuideInitModelData.value = guideInitModelDataList[currentIndex];
  }

  void onNextTap() async {
    currentIndex++;
    if (currentIndex >= guideInitModelDataList.length) {
      // currentIndex = 0;
      print('引导页面结束');

      if (mlIsVip) {
        // 直接切换根视图，无动画，类似原生切换根视图
        Get.offAll(
          () => const TabMainPage(),
          binding: TabMainBinding(),
          transition: Transition.noTransition, // 取消动画
        );
      } else {
        await SubTool.toSubPage(SubTransModel(fromPostion: '新人'));
        // 直接切换根视图，无动画，类似原生切换根视图
        Get.offAll(
          () => const TabMainPage(),
          binding: TabMainBinding(),
          transition: Transition.noTransition, // 取消动画
        );
      }
      // Get.offAllNamed(RouteName.tabMain);
    } else {
      currentGuideInitModelData.value = guideInitModelDataList[currentIndex];
    }
  }
}
