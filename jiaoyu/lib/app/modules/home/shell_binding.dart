import 'package:get/get.dart';

import '../practice/practice_controller.dart';
import '../profile/profile_controller.dart';
import 'shell_controller.dart';

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ShellController.new);
    Get.lazyPut(PracticeController.new);
    Get.lazyPut(ProfileController.new);
  }
}
