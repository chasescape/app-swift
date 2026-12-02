import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/native/image_picker_util.dart';

class EraseGuideController extends GetxController {
  /// SharedPreferences key
  static const String _hasSeenGuideKey = 'has_seen_erase_guide';

  @override
  void onInit() {
    super.onInit();
  }

  /// 返回
  void onBackTap() {
    Get.back();
  }

  /// 检查是否已经看过引导
  static Future<bool> hasSeenGuide() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hasSeenGuideKey) ?? false;
  }

  /// 标记已经看过引导
  static Future<void> markGuideAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenGuideKey, true);
  }

  /// 开始擦除 - 选择图片并跳转
  Future<void> onStartErase() async {
    // 标记已看过引导
    await markGuideAsSeen();

    // 选择图片
    final photoModel = await ImagePickerUtil().pickImageFromAlbumBackModel();
    final photo = photoModel?.sourceUrl ?? '';
    final photoMd5 = photoModel?.photoMd5 ?? '';

    debugPrint('photo: $photo');
    if (photo.isNotEmpty) {
      Get.offNamed(
        RouteName.eraseEditorPage,
        arguments: {'photo': photo, 'photoMd5': photoMd5},
      );
    }
  }
}

