import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/loading/controller/matting_loading_controller.dart';

class MattingLoadingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MattingLoadingController>(() => MattingLoadingController());
  }
}

