import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module_detail/service/module_detail_service.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/pages/tab_main/binding/tab_main_binding.dart';
import 'package:ttfluttersdk/pages/tab_main/page/tab_main_page.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';
import 'package:ttfluttersdk/util/store1/pre_tool.dart';

var isShowTabFlag = false;

class MlCopyController extends GetxController {
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
    Future.delayed(Duration(milliseconds: 500), () {
      toNextPage();
    });
  }

  void toNextPage() async {
    final re1 = await ModuleDetailService().getTabInfo();
    isShowTabFlag = re1;
    print('isShowTabFlag: $isShowTabFlag');

    final isFirstLoadApplication = await PreTool.getIsFirstLoadApplication();

    if (isFirstLoadApplication) {
      Get.offAllNamed(RouteName.entryInit);
      PreTool.setIsFirstLoadApplication(false);
    } else {
      if (!mlIsVip) {
        final model = SubTransModel(fromPostion: '启动');
        model.isFromAuto = true;
        await Get.toNamed(SubTool.subPageRoute(), arguments: model);
      }

      Get.offAll(
        () => const TabMainPage(),
        binding: TabMainBinding(),
        transition: Transition.noTransition,
      );
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
