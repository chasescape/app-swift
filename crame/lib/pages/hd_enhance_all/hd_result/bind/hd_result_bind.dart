import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_result/controller/hd_result_controller.dart';

class HdResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HdResultController>(() => HdResultController());
  }
}

