import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/test/controller/ai_test_page_controller.dart';

class AITestPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AITestPageController>(() => AITestPageController());
  }
}

