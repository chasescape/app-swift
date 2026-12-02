import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

import '../../../route/route_name.dart';

/// 订阅相关页面跳转工具类
///
/// 提供统一的页面跳转方法，用于跳转到订阅页面和付费页面
class SubTool {
  /// 跳转到订阅页面
  ///
  /// [subTransModel] 订阅页面传递的数据模型，包含来源位置等信息
  ///
  /// 返回 [Future<bool>]：
  /// - `true` 表示操作成功（如订阅成功）
  /// - `false` 表示操作失败或用户取消
  static Future<bool> toSubPage(SubTransModel subTransModel) async {
    // if (mlIsReView) {
    //   return await SubTool.toPayPage(subTransModel);
    // }
    await Get.toNamed(subPageRoute(), arguments: subTransModel);
    // if (result is bool) {
    //   return result;
    // }
    return mlIsVip;
  }

  /// 跳转到付费页面
  ///
  /// [subTransModel] 付费页面传递的数据模型，包含来源位置等信息
  ///
  /// 返回 [Future<bool>]：
  /// - `true` 表示操作成功（如支付成功）
  /// - `false` 表示操作失败或用户取消
  static Future<bool> toPayPage(SubTransModel subTransModel) async {
    await Get.toNamed(RouteName.aiPayPage, arguments: subTransModel);
    return mlIsVip;
  }

  /// 当前订阅页路由。A 组走旧样式，B 组走当前新样式。
  ///
  /// synchronizeLunarlatitude 为 true 时是测试包，匹配业务 code 1332；
  /// 为 false 时是正式包，匹配业务 code 1331。
  /// 没有匹配结果，或 abValue 不是 B 时，使用 A 组。
  static String subPageRoute() {
    var route =
        isSubscriptionGroupA ? RouteName.aiSubPageA : RouteName.aiSubPageB;
        // route = RouteName.aiSubPageA;
    print('当前订阅页路由: $route');
    return route;
  }

  static bool get isSubscriptionGroupA {
    final matchCode = MLConfig.synchronizeLunarlatitude ? 1332 : 1331;
    final items =
        BergallCoordination.overstretchPieceCarnality.blackoutPfalz
            ?.askforitNijmegenKs ??
        [];
    for (final item in items) {
      if (item.outrankBeatShoofly == matchCode) {
        return item.sufferSinkImpressionismTom != 'B';
      }
    }
    return true;
  }
}
