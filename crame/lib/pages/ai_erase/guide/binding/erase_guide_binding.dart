import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/ai_erase/guide/controller/erase_guide_controller.dart';

class EraseGuideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EraseGuideController>(() => EraseGuideController());
  }
}

