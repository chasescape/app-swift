import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/service/image_matting_service.dart';
import 'package:ttfluttersdk/route/route_name.dart';

class MattingLoadingController extends GetxController {
  /// 裁剪后的图片URL
  late String imagePath;

  /// 图片MD5
  late String photoMd5;

  /// 原始图片URL
  late String originalPhoto;

  final _service = ImageMattingService();
  
  /// 标记页面是否已关闭
  bool _isClosed = false;

  @override
  void onInit() {
    super.onInit();
    imagePath = Get.arguments?['photo'] ?? '';
    photoMd5 = Get.arguments?['photoMd5'] ?? '';
    originalPhoto = Get.arguments?['originalPhoto'] ?? '';

    debugPrint(
        'MattingLoadingController: imagePath=$imagePath, photoMd5=$photoMd5');

    // 开始处理
    _startProcessing();
  }

  /// 返回按钮点击
  void onBackTap() {
    _isClosed = true;
    Get.back();
  }

  /// 开始处理
  Future<void> _startProcessing() async {
    final startTime = DateTime.now();

    try {
      // 调用抠图接口
      final result = await _service.mattingImage(
        imgUrl: imagePath,
        userImgMd5: photoMd5,
      );

      // 如果页面已关闭，不再处理
      if (_isClosed) {
        return;
      }

      // 确保至少等待3秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 3000) {
        await Future.delayed(Duration(milliseconds: 3000 - elapsed));
      }

      // 再次检查页面是否已关闭（可能在等待期间关闭）
      if (_isClosed) {
        return;
      }

      // 检查是否需要充值/订阅
      if (result.needSubscribe) {
        EasyLoading.showToast('请充值或订阅会员');
        Get.back();
        return;
      }

      if (result.success && result.resultUrl.isNotEmpty) {
        // 处理成功，跳转到抠图结果页
        Get.offNamed(
          RouteName.imageMattingPage,
          arguments: {
            'originalPhoto': originalPhoto,
            'croppedPhoto': imagePath,
            'mattingPhoto': result.resultUrl,
          },
        );
      } else {
        // 处理失败
        debugPrint('抠图失败: ${result.message}');
        EasyLoading.showToast(
            result.message.isNotEmpty ? result.message : '处理失败，请重试');
        Get.back();
      }
    } catch (e) {
      debugPrint('处理异常: $e');

      // 如果页面已关闭，不再处理
      if (_isClosed) {
        return;
      }

      // 确保至少等待3秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 3000) {
        await Future.delayed(Duration(milliseconds: 3000 - elapsed));
      }

      // 再次检查页面是否已关闭
      if (_isClosed) {
        return;
      }

      Get.snackbar('错误', '处理失败，请重试');
      Get.back();
    }
  }
}

