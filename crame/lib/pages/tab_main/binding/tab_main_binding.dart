import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/home/binding/home_binding.dart';
import 'package:ttfluttersdk/pages/module/binding/module_binding.dart';
import 'package:ttfluttersdk/pages/tab_main/controller/tab_main_controller.dart';

class TabMainBinding extends Bindings {
  @override
  void dependencies() {
    ModuleBinding().dependencies();
    Get.lazyPut<TabMainController>(() => TabMainController());
  }
}

