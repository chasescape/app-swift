import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_enhance/controller/hd_enhance_controller.dart';

class HdEnhanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HdEnhanceController>(() => HdEnhanceController());
  }
}

