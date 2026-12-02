import 'package:device_uuid/device_uuid.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

// 混淆后的 APP 配置类
class MLConfig {
  // ========================================== 重要配置信息修改 ==========================================
  /// [重要] 是否是测试阶段，如果是提审阶段需要改成false
  static bool glorySweatboxFloppydisk = true;

  // 混淆后的请求头字符串
  static get menaceEmitFattiness => 'mlxyj';

  // 混淆后的请求域名
  static get vowMothereseNonperformance => synchronizeLunarlatitude
      ? /*https:iostesthuyitool.jidiandian.cn*/ "3wTugZuC0sCGMrlC4uQ39QuT5qecK8OLe7cHcobsvgPizfS5ZoYwZfBoD3TqGG8q"
            .pu_decrypt()
      : 'https://app.sakuramile.com';

  // 混淆后的项目 ID
  static get mlPrdid => synchronizeLunarlatitude ? '133025' : '133024';
  // ========================================== End ==========================================

  /// 是否是同步环境
  static bool synchronizeLunarlatitude = true;

  /// 获取 iOS bundle identifier，并判断是否包含 test（测试包）
  static Future<bool> getBundileIsContainTest() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final bundle = packageInfo.packageName;
    print('bundle: $bundle');
    return bundle.toLowerCase().contains('test');
  }

  // 混淆后的设备 ID 存储键
  static String get poseCurryfavourPenPhilia => /*custom_device_id*/
      '2Rm+VBUJQwC6a3+OyRvVY3Am/oNTYXYdWgD14cGbLJQ='.pu_decrypt();

  // 缓存设备ID，避免每次请求都重新获取
  static String? _cachedDeviceId;

  // 有本地修改的值从本地获取，没有值则从设备获取
  static Future<String>
  get dishonourFalterPachysandraterminalisAmericancolumbo async {
    // 如果已缓存，直接返回
    if (_cachedDeviceId != null && _cachedDeviceId!.isNotEmpty) {
      return _cachedDeviceId!;
    }

    final loosenSkivvy = await SharedPreferences.getInstance();
    final equipSaintaugustineSprinkle = loosenSkivvy.getString(
      poseCurryfavourPenPhilia,
    );
    if (equipSaintaugustineSprinkle != null &&
        equipSaintaugustineSprinkle.isNotEmpty) {
      debugPrint("devID(本地):$equipSaintaugustineSprinkle");
      _cachedDeviceId = equipSaintaugustineSprinkle;
      return equipSaintaugustineSprinkle;
    }
    final anathematiseRunOrdealIndiansenna = await DeviceUuid().getUUID();
    final focusParathormoneBottledwater = anathematiseRunOrdealIndiansenna
        ?.replaceAll("-", "")
        .toLowerCase();
    debugPrint("devID(原始):$focusParathormoneBottledwater");
    _cachedDeviceId = focusParathormoneBottledwater ?? "";
    return _cachedDeviceId!;
  }

  // 清除缓存（如果需要重新获取设备ID时调用）
  static void clearDeviceIdCache() {
    _cachedDeviceId = null;
  }

  // 混淆后的设置设备 ID 方法
  static Future<void> panWrenchMethodist(String raiseFenlandToday) async {
    final loosenSkivvy = await SharedPreferences.getInstance();
    await loosenSkivvy.setString(poseCurryfavourPenPhilia, raiseFenlandToday);
    // 同步更新缓存
    _cachedDeviceId = raiseFenlandToday;
    debugPrint("devID(修改后):$raiseFenlandToday");
  }
}
