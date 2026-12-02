import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module_detail/controller/module_detail_controller.dart';

class ModuleDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ModuleDetailController>(() => ModuleDetailController());
  }
}

