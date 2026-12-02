import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_session_controller.dart';
import '../../routes/app_routes.dart';

class AdminLoginController extends GetxController {
  final account = TextEditingController();
  final password = TextEditingController();
  final obscurePassword = true.obs;

  void submit() {
    final session = Get.find<AdminSessionController>();
    if (!session.login(account: account.text, password: password.text)) {
      Get.snackbar('验证失败', '管理员账号或密码不正确。');
      return;
    }
    Get.offNamed(AppRoutes.questionAdmin);
  }

  @override
  void onClose() {
    account.dispose();
    password.dispose();
    super.onClose();
  }
}
