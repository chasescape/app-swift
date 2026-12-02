import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/mine/controller/mine_person_page_controller.dart';

class HomePersonBind implements Bindings {
  @override
  void dependencies() {
    Get.put<MinePersonPageController>(MinePersonPageController());
  }
}