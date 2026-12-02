import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/merge_result_page/controller/merge_result_page_controller.dart';

class MergeResultPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MergeResultPageController>(() => MergeResultPageController());
  }
}

