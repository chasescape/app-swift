import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/guide_entry/controller/entry_init_controller.dart';

// 启动页面初始化绑定
class EntryInitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EntryInitController>(() => EntryInitController());
  }
}