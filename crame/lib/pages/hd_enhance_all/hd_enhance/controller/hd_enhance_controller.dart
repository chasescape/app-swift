import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

/// 分辨率枚举
enum Resolution {
  p720,
  p1080,
  k2,
  k4,
}

extension ResolutionExtension on Resolution {
  String get displayName {
    switch (this) {
      case Resolution.p720:
        return '720p';
      case Resolution.p1080:
        return '1080p';
      case Resolution.k2:
        return '2K';
      case Resolution.k4:
        return '4K';
    }
  }

  /// 接口参数值
  String get apiValue {
    switch (this) {
      case Resolution.p720:
        return '720';
      case Resolution.p1080:
        return '1080';
      case Resolution.k2:
        return '2k';
      case Resolution.k4:
        return '4k';
    }
  }
}

class HdEnhanceController extends GetxController {
  /// 图片路径
  late String imagePath;
  
  /// 图片MD5
  late String photoMd5;

  /// 当前选中的分辨率
  final selectedResolution = Resolution.k4.obs;

  /// 清晰度值 (0-100)
  final clarity = 50.0.obs;

  /// 饱和度值 (0-100)
  final saturation = 50.0.obs;

  /// 是否正在处理
  final isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    // 获取传入的图片路径和MD5
    imagePath = Get.arguments?['photo'] ?? '';
    photoMd5 = Get.arguments?['photoMd5'] ?? '';
    debugPrint('HdEnhanceController imagePath: $imagePath, photoMd5: $photoMd5');
  }

  /// 返回按钮点击
  void onBackTap() {
    Get.back();
  }

  /// 选择分辨率
  void selectResolution(Resolution resolution) {
    selectedResolution.value = resolution;
    TraceProcess.beautyAciton(4, 10, resolution.apiValue, '首页高清');

  }

  /// 更新清晰度
  void updateClarity(double value) {
    clarity.value = value;
  }

  /// 更新饱和度
  void updateSaturation(double value) {
    saturation.value = value;
  }

  /// 开始高清化
  Future<void> startEnhance() async {
    if (isProcessing.value) return;


    if (!mlIsVip) {
      await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
      if (!mlIsVip) {
        return;
      }
    }
        TraceProcess.beautyAciton(5, 10, selectedResolution.value.apiValue, '首页高清');

    debugPrint('开始高清化');
    debugPrint('分辨率: ${selectedResolution.value.displayName}');
    debugPrint('清晰度: ${clarity.value}');
    debugPrint('饱和度: ${saturation.value}');
    
    // 跳转到加载页面
    Get.toNamed(
      RouteName.hdLoadingPage,
      arguments: {
        'photo': imagePath,
        'photoMd5': photoMd5,
        'resolution': selectedResolution.value.apiValue,
        'clarity': clarity.value,
        'saturation': saturation.value,
      },
    );
  }
}

