import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_session_controller.dart';
import '../../routes/app_routes.dart';

class AdminGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!Get.find<AdminSessionController>().isAdmin.value) {
      return const RouteSettings(name: AppRoutes.adminLogin);
    }
    return null;
  }
}
