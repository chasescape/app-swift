import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/ai_erase/loading/controller/erase_loading_controller.dart';

class EraseLoadingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EraseLoadingController>(() => EraseLoadingController());
  }
}

