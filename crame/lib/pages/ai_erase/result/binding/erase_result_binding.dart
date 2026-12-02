import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/ai_erase/result/controller/erase_result_controller.dart';

class EraseResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EraseResultController>(() => EraseResultController());
  }
}

