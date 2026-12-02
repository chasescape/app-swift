import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import '../../../env/app_env.dart';

class ProfileLogic extends GetxController {
  final userCoins = 100.obs;
  final userName = 'Travel Explorer'.obs;
  final userEmail = 'traveler@example.com'.obs;

  /// 打开隐私政策
  void openPrivacyPolicy() {
    final env = AppEnv();
    final privacyUrl = env.h5Privacy;
    
    if (privacyUrl.isEmpty) {
      Get.snackbar(
        'Error',
        'Privacy policy URL not configured',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFef4444),
        colorText: Colors.white,
      );
      return;
    }
    
    Get.toNamed(
      Routes.webview,
      arguments: {
        'url': privacyUrl,
        'title': 'Privacy Policy',
        'textZoom': 200, // 字体缩放 200%
      },
    );
  }

  /// 打开用户协议
  void openTermsOfService() {
    final env = AppEnv();
    final userUrl = env.h5User;
    
    if (userUrl.isEmpty) {
      Get.snackbar(
        'Error',
        'Terms of service URL not configured',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFef4444),
        colorText: Colors.white,
      );
      return;
    }
    
    Get.toNamed(
      Routes.webview,
      arguments: {
        'url': userUrl,
        'title': 'Terms of Service',
        'textZoom': 200, // 字体缩放 200%
      },
    );
  }

}
