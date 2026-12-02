import 'dart:async';
import 'package:flutter_easyloading/flutter_easyloading.dart';

/// EasyLoading 辅助工具类
/// 提供带超时自动关闭的 show 方法
class EasyLoadingHelper {
  static Timer? _timeoutTimer;

  /// 显示加载提示，20秒后自动关闭
  /// [status] 显示的文字
  /// [maskType] 遮罩类型，默认为 black（禁止交互）
  static void show({
    String? status,
    EasyLoadingMaskType maskType = EasyLoadingMaskType.black,
  }) {
    // 先取消之前的定时器
    _timeoutTimer?.cancel();
    
    // 显示加载提示
    EasyLoading.show(
      status: status,
      maskType: maskType,
      dismissOnTap: false,
    );

    // 设置20秒后自动关闭
    _timeoutTimer = Timer(const Duration(seconds: 20), () {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      _timeoutTimer?.cancel();
      _timeoutTimer = null;
    });
  }

  /// 关闭加载提示
  static void dismiss() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    EasyLoading.dismiss();
  }

  /// 显示成功提示
  static void showSuccess(String status) {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    EasyLoading.showSuccess(status);
  }

  /// 显示错误提示
  static void showError(String status) {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    EasyLoading.showError(status);
  }

  /// 显示信息提示
  static void showInfo(String status) {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    EasyLoading.showInfo(status);
  }

  /// 显示Toast提示
  static void showToast(String status) {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
    EasyLoading.showToast(status);
  }
}

