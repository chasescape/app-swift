import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module/controller/module_controller.dart';

class ModuleBinding extends Bindings {
  @override
  void dependencies() {
    // ModuleDetailBinding 应该在导航到 moduleDetail 页面时由路由系统自动加载
    // 不应该在这里提前加载，否则会导致路由信息错误
    Get.lazyPut<ModuleController>(() => ModuleController());
  }
}

