import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_sub_page_controller.dart';

class AiSubPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AiSubPageController>(AiSubPageController());
  }
}

