import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/image_saver.dart';

class HdResultController extends GetxController {
  /// 原始图片路径
  late String originalPhoto;
  
  /// 处理后的图片路径
  late String resultPhoto;
  
  /// 是否正在对比（长按显示原图）
  final isComparing = false.obs;

  var applyValue = '';

  @override
  void onInit() {
    super.onInit();
    originalPhoto = Get.arguments?['originalPhoto'] ?? '';
    resultPhoto = Get.arguments?['resultPhoto'] ?? '';
    applyValue = Get.arguments?['resolution'] ?? '';
    debugPrint('HdResultController: originalPhoto=$originalPhoto');
    debugPrint('HdResultController: resultPhoto=$resultPhoto');
  }

  /// 关闭按钮点击
  void onCloseTap() {
    // 返回到首页
            TraceProcess.beautyAciton(7, 10, applyValue, '首页高清');

    Get.until((route) => route.isFirst);
  }

  /// 开始对比（长按）
  void startCompare() {
    isComparing.value = true;
  }

  /// 结束对比
  void endCompare() {
    isComparing.value = false;
  }

  /// 保存照片
  Future<void> savePhoto() async {
    if (resultPhoto.isEmpty) {
      Get.snackbar('错误', '没有可保存的图片');
      return;
    }
                TraceProcess.beautyAciton(6, 10, applyValue, '首页高清');

    await ImageSaver.saveImage(resultPhoto);
  }
}

