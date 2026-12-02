import 'package:get/get.dart';

class AdminSessionController extends GetxController {
  final isAdmin = false.obs;

  bool login({required String account, required String password}) {
    final valid = account.trim() == 'admin' && password == 'admin123';
    isAdmin.value = valid;
    return valid;
  }

  void logout() => isAdmin.value = false;
}
