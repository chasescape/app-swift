import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_enhance/service/hd_enhance_service.dart';
import 'package:ttfluttersdk/route/route_name.dart';

class HdLoadingController extends GetxController {
  /// 原始图片路径
  late String imagePath;

  /// 图片MD5
  late String photoMd5;

  /// 分辨率
  late String resolution;

  /// 清晰度
  late double clarity;

  /// 饱和度
  late double saturation;

  final _service = HdEnhanceService();

  var isAllowJumpNextPage = true;

  @override
  void onInit() {
    super.onInit();
    imagePath = Get.arguments?['photo'] ?? '';
    photoMd5 = Get.arguments?['photoMd5'] ?? '';
    resolution = Get.arguments?['resolution'] ?? '4k';
    clarity = Get.arguments?['clarity'] ?? 50.0;
    saturation = Get.arguments?['saturation'] ?? 50.0;

    debugPrint(
      'HdLoadingController: imagePath=$imagePath, photoMd5=$photoMd5, resolution=$resolution',
    );

    // 开始处理
    _startProcessing();
  }

  /// 返回按钮点击
  void onBackTap() {
    isAllowJumpNextPage = false;

    Get.back();
  }

  /// 开始处理
  Future<void> _startProcessing() async {
    final startTime = DateTime.now();

    try {
      // 调用高清化接口
      final result = await _service.upscaleImage(
        imgUrl: imagePath,
        resolution: resolution,
        userImgMd5: photoMd5,
      );

      // 确保至少等待3秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 3000) {
        await Future.delayed(Duration(milliseconds: 3000 - elapsed));
      }

      // 检查是否需要充值/订阅
      if (result.needSubscribe) {
        EasyLoading.showToast('请充值或订阅会员');
        Get.back();
        return;
      }
      if (!isAllowJumpNextPage) {
        return;
      }
      if (result.success && result.resultUrl.isNotEmpty) {
             if (!isAllowJumpNextPage) {
        return;
      }
        // 处理成功，跳转到结果页
        Get.offNamed(
          RouteName.hdResultPage,
          arguments: {
            'originalPhoto': imagePath,
            'resultPhoto': result.resultUrl,
          },
        );
      } else {
        // 处理失败
        debugPrint('高清化失败: ${result.message}');
        EasyLoading.showToast(
          result.message.isNotEmpty ? result.message : '处理失败，请重试',
        );
        Get.back();
      }
    } catch (e) {
      debugPrint('处理异常: $e');

      // 确保至少等待3秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 3000) {
        await Future.delayed(Duration(milliseconds: 3000 - elapsed));
      }

      Get.snackbar('错误', '处理失败，请重试');
      Get.back();
    }
  }
}
