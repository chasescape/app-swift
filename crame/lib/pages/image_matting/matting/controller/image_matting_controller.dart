import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';

/// 尺寸比例枚举
enum AspectRatioType {
  original, // 原始
  ratio1x1, // 1:1
  ratio3x4, // 3:4
  ratio16x9, // 16:9
  ratio4x3, // 4:3
  ratio9x16, // 9:16
}

extension AspectRatioTypeExtension on AspectRatioType {
  String get displayName {
    switch (this) {
      case AspectRatioType.original:
        return '原始';
      case AspectRatioType.ratio1x1:
        return '1:1';
      case AspectRatioType.ratio3x4:
        return '3:4';
      case AspectRatioType.ratio16x9:
        return '16:9';
      case AspectRatioType.ratio4x3:
        return '4:3';
      case AspectRatioType.ratio9x16:
        return '9:16';
    }
  }

  double? get ratio {
    switch (this) {
      case AspectRatioType.original:
        return null;
      case AspectRatioType.ratio1x1:
        return 1.0;
      case AspectRatioType.ratio3x4:
        return 3.0 / 4.0;
      case AspectRatioType.ratio16x9:
        return 16.0 / 9.0;
      case AspectRatioType.ratio4x3:
        return 4.0 / 3.0;
      case AspectRatioType.ratio9x16:
        return 9.0 / 16.0;
    }
  }

  String get imageName {
    switch (this) {
      case AspectRatioType.original:
        return 'tk_0';
      case AspectRatioType.ratio1x1:
        return 'tk_1';
      case AspectRatioType.ratio3x4:
        return 'tk_2';
      case AspectRatioType.ratio16x9:
        return 'tk_3';
      case AspectRatioType.ratio4x3:
        return 'tk_4';
      case AspectRatioType.ratio9x16:
        return 'tk_5';
      default:
        return 'tk_0';
    }
  }
}

/// 背景颜色模型
class BackgroundColor {
  final Color color;
  final bool isTransparent;
  final String name;

  const BackgroundColor({
    required this.color,
    this.isTransparent = false,
    this.name = '',
  });
}

class ImageMattingController extends GetxController {
  /// 原始图片URL
  late String originalPhoto;

  /// 裁剪后的图片URL
  late String croppedPhoto;

  /// 抠图结果URL
  late String mattingPhoto;

  /// 是否已经抠图
  final hasMattingDone = false.obs;

  /// 是否正在对比
  final isComparing = false.obs;

  /// 是否显示背景设置面板
  final showBackgroundPanel = false.obs;

  /// 选中的背景颜色索引
  final selectedColorIndex = 0.obs;

  /// 选中的尺寸比例
  final selectedAspectRatio = AspectRatioType.original.obs;

  String get applyValue {
    return 'color:${selectedColorIndex.value}_ratio:${selectedAspectRatio.value.displayName}';
  }

  /// 合成结果的Key
  final GlobalKey compositeKey = GlobalKey();

  /// 背景颜色列表
  final List<BackgroundColor> backgroundColors = [
    BackgroundColor(color: Colors.transparent, isTransparent: true, name: '透明'),
    BackgroundColor(color: Colors.white, name: '白色'),
    BackgroundColor(color: Color(0xFFFF728E), name: '粉红'),
    BackgroundColor(color: Color(0xFFFFB347), name: '橙色'),
    BackgroundColor(color: Color(0xFFBEFF47), name: '绿色'),
    BackgroundColor(color: Color(0xFF47C8FF), name: '蓝色'),
    BackgroundColor(color: Color(0xFF9B59B6), name: '紫色'),
    BackgroundColor(color: Color(0xFF2C3E50), name: '深灰'),
  ];

  /// 尺寸比例列表
  final List<AspectRatioType> aspectRatios = [
    AspectRatioType.original,
    AspectRatioType.ratio1x1,
    AspectRatioType.ratio3x4,
    AspectRatioType.ratio16x9,
    AspectRatioType.ratio4x3,
    AspectRatioType.ratio9x16,
  ];

  @override
  void onInit() {
    super.onInit();
    originalPhoto = Get.arguments?['originalPhoto'] ?? '';
    croppedPhoto = Get.arguments?['croppedPhoto'] ?? '';
    mattingPhoto = Get.arguments?['mattingPhoto'] ?? '';

    // 如果传入了抠图结果，说明已经抠图完成
    if (mattingPhoto.isNotEmpty) {
      hasMattingDone.value = true;
    }

    debugPrint('ImageMattingController: originalPhoto=$originalPhoto');
    debugPrint('ImageMattingController: croppedPhoto=$croppedPhoto');
    debugPrint('ImageMattingController: mattingPhoto=$mattingPhoto');
  }

  /// 返回
  void onBackTap() {
    TraceProcess.beautyAciton(7, 11, applyValue, '首页抠图');

    if (showBackgroundPanel.value) {
      showBackgroundPanel.value = false;
    } else {
      Get.until((route) => route.isFirst);
      // Get.back();
    }
  }

  /// 一键抠图点击
  void onMattingTap() {
    if (hasMattingDone.value) {
      EasyLoading.showToast('已完成抠图');
      return;
    }

    // 这里不需要再次调用抠图，因为已经在Loading页面完成了
    EasyLoading.showToast('抠图功能已在加载时完成');
  }

  /// 背景设置点击
  void onBackgroundSettingTap() {
    if (!hasMattingDone.value) {
      EasyLoading.showToast('请先进行一键抠图');
      return;
    }
    showBackgroundPanel.value = true;
    //  TraceProcess.beautyAciton(4, 11, applyValue, '首页抠图');

  }

  /// 选择背景颜色
  void selectBackgroundColor(int index) {
    selectedColorIndex.value = index;

    TraceProcess.beautyAciton(4, 11, applyValue, '首页抠图');
        TraceProcess.beautyAciton(5, 11, applyValue, '首页抠图');

  }

  /// 选择尺寸比例
  void selectAspectRatio(AspectRatioType ratio) {
    selectedAspectRatio.value = ratio;
         TraceProcess.beautyAciton(4, 11, applyValue, '首页抠图');
                 TraceProcess.beautyAciton(5, 11, applyValue, '首页抠图');


  }

  /// 确认背景设置
  void confirmBackgroundSetting() {
    showBackgroundPanel.value = false;
  }

  /// 开始对比
  void startCompare() {
    isComparing.value = true;
  }

  /// 结束对比
  void endCompare() {
    isComparing.value = false;
  }

  /// 获取当前背景颜色
  BackgroundColor get currentBackgroundColor =>
      backgroundColors[selectedColorIndex.value];

  /// 保存照片
  Future<void> savePhoto() async {
                     TraceProcess.beautyAciton(6, 11, applyValue, '首页抠图');

    if (!hasMattingDone.value) {
      EasyLoading.showToast('请先进行一键抠图');
      return;
    }

    // 检查权限
    final permissionStatus = await Permission.photos.request();
    if (!permissionStatus.isGranted) {
      Get.snackbar("权限被拒绝", "需要相册权限才能继续", duration: const Duration(seconds: 5));
      return;
    }

    EasyLoading.show(status: '保存中...');

    try {
      // 获取合成图片
      final boundary =
          compositeKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        EasyLoading.showError('保存失败');
        return;
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        EasyLoading.showError('保存失败');
        return;
      }

      final imageBytes = byteData.buffer.asUint8List();

      // 保存到相册
      final result = await ImageGallerySaver.saveImage(
        Uint8List.fromList(imageBytes),
      );

      EasyLoading.dismiss();

      if (result['isSuccess']) {
        EasyLoading.showSuccess("保存成功");
      } else {
        EasyLoading.showError("保存失败");
      }
    } catch (e) {
      EasyLoading.dismiss();
      debugPrint('保存失败: $e');
      EasyLoading.showError('保存失败');
    }
  }

  /// 获取图片数据
  Future<Uint8List?> getImageBytes(String url) async {
    try {
      final response = await Dio().get<Uint8List>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data;
    } catch (e) {
      debugPrint('获取图片失败: $e');
      return null;
    }
  }
}
