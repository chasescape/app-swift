import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/login_page/service/login_page_service.dart';
import 'package:ttfluttersdk/util/countdown_storage.dart';

class LoginPageController extends GetxController {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController verifyController = TextEditingController();

  var codeText = '获取验证码'.obs;
  var codeRunning = false.obs; // 是否正在倒计时
  Timer? _timer;
  int _left = 120;

  @override
  void onReady() {
    super.onReady();
    _restoreCountdown(); // 进入页面就恢复
  }

  @override
  void onClose() {
    _timer?.cancel(); // 只停 Timer，不删时间戳
    super.onClose();
  }

  /* 恢复倒计时（App 被杀再进也能继续）*/
  void _restoreCountdown() {
    final expireAt = CountDownStorage.getExpireAt();
    if (expireAt == null) return;

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final left = expireAt - now;
    if (left <= 0) {
      CountDownStorage.clearExpireAt();
      return;
    }

    _left = left;
    codeRunning.value = true;
    codeText.value = '$_left秒后可重新获取';
    _startCountdown();
  }

  /* 开始/继续倒计时 */
  void _startCountdown() {
    codeRunning.value = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      _left--;
      if (_left <= 0) {
        _timer?.cancel();
        codeRunning.value = false;
        codeText.value = '获取验证码';
        await CountDownStorage.clearExpireAt();
      } else {
        codeText.value = '$_left秒后可重新获取';
        final expireAt = DateTime.now().millisecondsSinceEpoch ~/ 1000 + _left;
        await CountDownStorage.setExpireAt(expireAt);
      }
    });
  }

  // 获取验证码逻辑
  Future<void> getVerificationCode() async {
    print('手机号: ${phoneController.text}, 验证码: ${verifyController.text}');
    if (codeRunning.value) return;

    if (phoneController.text.trim().isEmpty) {
      EasyLoading.showError('请输入手机号！');
      return;
    }
    codeText.value = '...';
    EasyLoading.show(status: '发送中...');

    final model = await LoginPageService().getVerifyCode(phoneController.text);
    EasyLoading.dismiss();

    EasyLoading.showSuccess('验证码已发送');
    final expireAt = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 120;
    await CountDownStorage.setExpireAt(expireAt);
    _left = 120;
    _startCountdown();

    return model;
  }

  // 登录逻辑
  Future<dynamic> login() async {
    print('手机号: ${phoneController.text}, 验证码: ${verifyController.text}');
    if (phoneController.text.trim().isEmpty) {
      EasyLoading.showError('请输入手机号！');
      return 0;
    }
    if (verifyController.text.trim().isEmpty) {
      EasyLoading.showError('请输入验证码！');
      return 0;
    }

    final model = await LoginPageService().toBindPhone(
      phoneController.text,
      verifyController.text,
    );

    return model;
  }
}
