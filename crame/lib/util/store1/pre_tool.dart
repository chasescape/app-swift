import 'package:shared_preferences/shared_preferences.dart';
/// 偏好设置存储
class PreTool {
  /// 是否首次加载应用的键
  static const String isFirstLoadApplicationKey = "isFirstLoadApplication";

  /// 设置是否首次加载应用
  static void setIsFirstLoadApplication(bool isFirstLoadApplication) {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool(isFirstLoadApplicationKey, isFirstLoadApplication);
    });
  }
  /// 获取是否首次加载应用
  static Future<bool> getIsFirstLoadApplication() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(isFirstLoadApplicationKey) ?? true;
  }

  // /// 不是第一次启动的键
  // static const String isNotFirstLaunchKey = "isNotFirstLaunch";

  // /// 设置不是第一次启动
  // static Future<void> setIsNotFirstLaunch(bool isNotFirstLaunch) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setBool(isNotFirstLaunchKey, isNotFirstLaunch);
  // }

  // /// 获取是否不是第一次启动
  // static Future<bool> getIsNotFirstLaunch() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   return prefs.getBool(isNotFirstLaunchKey) ?? false;
  // }

  /// 订阅页倒计时结束时间戳的键
  static const String subscriptionCountdownEndTimeKey = "subscriptionCountdownEndTime";

  /// 设置订阅页倒计时结束时间戳
  static Future<void> setSubscriptionCountdownEndTime(int endTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(subscriptionCountdownEndTimeKey, endTime);
  }

  /// 获取订阅页倒计时结束时间戳
  static Future<int?> getSubscriptionCountdownEndTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(subscriptionCountdownEndTimeKey);
  }

  
  /// 清空所有偏好设置
  static cleanAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}