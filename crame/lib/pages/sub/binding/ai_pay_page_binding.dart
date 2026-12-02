import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_pay_page_controller.dart';

class AiPayPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AiPayPageController>(AiPayPageController());
  }
}

