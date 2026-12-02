import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_loading/controller/hd_loading_controller.dart';

class HdLoadingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HdLoadingController>(() => HdLoadingController());
  }
}

