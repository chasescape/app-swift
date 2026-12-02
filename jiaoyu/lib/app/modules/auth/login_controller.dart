import 'package:get/get.dart';

import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  final studentId = ''.obs;
  final password = ''.obs;
  final acceptedTerms = false.obs;

  void login() {
    if (!acceptedTerms.value) {
      Get.snackbar('请先阅读并同意协议', '勾选用户协议和隐私政策后才能进入。');
      return;
    }
    Get.offAllNamed(AppRoutes.shell);
  }

  void setAcceptedTerms(bool? value) => acceptedTerms.value = value ?? false;
}
