import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/login_page/controller/login_page_controller.dart';

class LoginPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginPageController>(() => LoginPageController());
  }
}

