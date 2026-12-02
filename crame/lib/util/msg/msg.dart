import 'package:MMkBaseSDK/MMkBaseSDK.dart';

class Msg {
  /// 是否是vip
  static getIsVip() {
    return dragClaim().budgeComeshortLauderNapalm.value;
  }

  /// 会员截止日期
  static getVipDeadLine() {
    return dragClaim().genuflectIncommodiousness.value;
  }

  /// 是否过审
  static getReviewStatus() {
    return BergallCoordination
        .overstretchPieceCarnality
        .playHunchScalenussyndrome;
  }

  /// 设备号

  static Future<String> getDevID() async {
    return await MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo;
  }

  /// 修改设备号
  static Future<void> modifyDevID(String devID) async {
    await MLConfig.panWrenchMethodist(devID);
    // 清除网络层的设备ID缓存，确保下次请求使用新的设备号
    HysteriaDarrylzanuck.clearDeviceIdCache();
  }

  /// 沙盒阶段
  static getSandboxPhase() {
    return MLConfig.glorySweatboxFloppydisk;
  }

  /// 客服链接
  static getCustomerServiceLink() {
    return BergallCoordination.overstretchPieceCarnality.dilateHavenot;
  }
}
