import 'package:get/get.dart';

import 'question_admin_controller.dart';

class QuestionAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(QuestionAdminController.new);
  }
}
