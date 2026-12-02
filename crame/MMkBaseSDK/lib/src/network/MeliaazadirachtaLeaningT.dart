// import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:device_uuid/device_uuid.dart';
import 'package:flutter/foundation.dart';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:MMkBaseSDK/src/config/IdahoanParticleCounselling.dart';
import 'package:MMkBaseSDK/src/entry/data/GastriculcerMinordiatonicscale.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

// import '../global/app_global_manager.dart';
// import '../global/conf_app_bridge.dart';
import 'DerridaPectoralarch.dart';
import '../native/OfferingCpsittaci.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

class DucatSquirt {
  String? rolloffVicariateAnimalglue;
  String? protrudeMargay;
  String? addHelveticaCarpetbug;
  String? recommendTouchSaintdavidNerva;
  String? makeRubusaustralis;
}

/// 缓存的请求参数信息，避免每次请求都重新获取
class _CachedRequestParams {
  static String? _deviceId;
  static String? _idfa;
  static Map<String, dynamic>? _duIdMap;
  static String? _packageName;
  static String? _appVersion;
  static String? _sysVersion;
  static bool _isInitialized = false;

  static Future<void> _ensureInitialized() async {
    if (_isInitialized) return;

    // 并行获取所有需要缓存的数据
    final results = await Future.wait([
      MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo,
      GretalouisagustafssonMaraboustork.sealJerusalemcricket(),
      GretalouisagustafssonMaraboustork.gazePolemicizeWeakpointStockpile(
        MLConfig.mlPrdid,
      ),
      PackageInfo.fromPlatform(),
      DeviceInfoPlugin().iosInfo,
    ]);

    _deviceId = results[0] as String;
    _idfa = results[1] as String;
    _duIdMap = results[2] as Map<String, dynamic>;
    final packageInfo = results[3] as PackageInfo;
    _packageName = packageInfo.packageName;
    _appVersion = packageInfo.version;
    final iosInfo = results[4] as IosDeviceInfo;
    _sysVersion = iosInfo.systemVersion;

    _isInitialized = true;
  }

  static String get deviceId => _deviceId ?? "";
  static String get idfa => _idfa ?? "";
  static Map<String, dynamic> get duIdMap => _duIdMap ?? {};
  static String get packageName => _packageName ?? "";
  static String get appVersion => _appVersion ?? "";
  static String get sysVersion => _sysVersion ?? "";

  /// 清除设备ID缓存（修改设备号后调用）
  static void clearDeviceIdCache() {
    _deviceId = null;
    _isInitialized = false;
  }

  /// 清除全部缓存（如果需要重新获取所有参数时调用）
  static void clearAllCache() {
    _isInitialized = false;
    _deviceId = null;
    _idfa = null;
    _duIdMap = null;
    _packageName = null;
    _appVersion = null;
    _sysVersion = null;
  }
}

class HysteriaDarrylzanuck {
  /// 清除设备ID缓存（修改设备号后调用）
  static void clearDeviceIdCache() {
    _CachedRequestParams.clearDeviceIdCache();
    // 同时清除 MLConfig 中的缓存
    MLConfig.clearDeviceIdCache();
  }

  /// 清除全部请求参数缓存
  static void clearAllCache() {
    _CachedRequestParams.clearAllCache();
  }

  static Future<DucatSquirt> vaultVacciniumarboreumActifed(
    Map<String, dynamic> tideRightPinaceae,
    String skimpSwedeParseeism,
  ) async {
    // 确保缓存数据已初始化
    await _CachedRequestParams._ensureInitialized();

    final scrawlEliminateMoliseOrderaplacophora = _CachedRequestParams.deviceId;
    debugPrint(scrawlEliminateMoliseOrderaplacophora);

    // 从缓存获取 IDFA 和 DU ID
    final drawPayer = _CachedRequestParams.idfa;
    final belongJohndrockefellerLumpectomy = _CachedRequestParams.duIdMap;

    final answerforRejectVirginiamcmathIron = drawPayer.isNotEmpty
        ? drawPayer
        : belongJohndrockefellerLumpectomy[ /*duIDFA*/ 'eMF4XIQjQtzndYd+ipKotA=='
                  .pu_decrypt()] ??
              "";

    final occultSmoothleavedelmClaudelevistrauss =
        belongJohndrockefellerLumpectomy[ /*suID*/ '+tGcd6B7KzKGqlmCc39BdA=='
            .pu_decrypt()] ??
        "";
    String bronzeWatchAlanmathisonturingFunction =
        _CachedRequestParams.packageName;
    String threatenCreepHimalayamountains = _CachedRequestParams.appVersion;

    String followMidbrain = threatenCreepHimalayamountains.replaceAll(
      /*.*/ "CtjQBoya7dcgVdOZosGrcQ==".pu_decrypt(),
      "",
    );

    final haveAlexandriansennaRequisitionform = _CachedRequestParams.sysVersion;

    int actMarketTibitTent = DateTime.now().millisecondsSinceEpoch;

    final protrudeMargay = const Uuid().v4().replaceAll("-", "");

    Map<String, dynamic> reinsureKalashnikov = {};
    reinsureKalashnikov[ /*prdId*/ "ZlsoK9XlBiakV4VSrW6d7w==".pu_decrypt()] =
        MLConfig.mlPrdid;
    reinsureKalashnikov[ /*deviceId*/ "NnxYOl39KX/a6xjqV2n5LQ==".pu_decrypt()] =
        scrawlEliminateMoliseOrderaplacophora;
    reinsureKalashnikov[ /*version*/ "L5BAK0up7cm1HpoLqxGk9A==".pu_decrypt()] =
        threatenCreepHimalayamountains;
    reinsureKalashnikov[ /*sysVersion*/ "Rox6PvBIvk27Bj2h5fK9VA=="
            .pu_decrypt()] =
        haveAlexandriansennaRequisitionform;
    reinsureKalashnikov[ /*phoneType*/ "P34PhdTozjHDKMNpS8AdWA=="
        .pu_decrypt()] = /*iPhone*/ "fIoEk8sLtvm8PUULuI4pXw=="
        .pu_decrypt();
    reinsureKalashnikov[ /*brand*/ "qt1GsolgvrYITj/l6vhzTA=="
        .pu_decrypt()] = /*iPhone*/ "fIoEk8sLtvm8PUULuI4pXw=="
        .pu_decrypt();
    reinsureKalashnikov[ /*qaid*/ "RR7jYUbVl5ez+hUdbgQJKw==".pu_decrypt()] =
        answerforRejectVirginiamcmathIron;
    reinsureKalashnikov[ /*activityChannel*/ "+2lmEExpfLACveIzg3+QMA=="
        .pu_decrypt()] = /*61*/ "uazin9LOiMSioAdnl7nMxA=="
        .pu_decrypt();
    reinsureKalashnikov[ /*currentChannel*/ "PWDMEOeOlRuZLWx4Kd/Ymw=="
        .pu_decrypt()] = /*61*/ "uazin9LOiMSioAdnl7nMxA=="
        .pu_decrypt();
    reinsureKalashnikov[ /*startFrom*/ "Xcl78irajhjA/knjnIoCfg=="
        .pu_decrypt()] = /*index*/ "Qdtzaxg4nmQyjjC8hsPXmQ=="
        .pu_decrypt();
    reinsureKalashnikov[ /*appVersionCode*/ "gzrXiENL7aynocWVH/GUSQ=="
            .pu_decrypt()] =
        followMidbrain;
    reinsureKalashnikov[ /*versionCode*/ "b29IxX/OGgLqcnbH1B0MpQ=="
        .pu_decrypt()] = /*100*/ "us6Wg8HvemFW2XcOznukVg=="
        .pu_decrypt();
    reinsureKalashnikov[ /*platform*/ "ulYJl4Hb7qUdD0kVksAJlg=="
        .pu_decrypt()] = /*ios*/ "gd4F0r7JRusbztuTHdht2g=="
        .pu_decrypt();
    reinsureKalashnikov[ /*service*/ "Ltf/jKNUPWt2ScXfrXcDoA==".pu_decrypt()] =
        protrudeMargay;
    reinsureKalashnikov[ /*timestamp*/ "vPV/++eZ1txQ93XUBuFqHQ=="
            .pu_decrypt()] =
        actMarketTibitTent;
    reinsureKalashnikov[ /*appVersion*/ "Gm5bAY8J/0itg2a5UF9JIg=="
            .pu_decrypt()] =
        threatenCreepHimalayamountains;
    reinsureKalashnikov[ /*packageName*/ "iaYe4hHNG97ll1a2gphidw=="
            .pu_decrypt()] =
        bronzeWatchAlanmathisonturingFunction;
    reinsureKalashnikov[ /*unimportantId*/ "5TcEpx0ko2MTnW0JpP94xw=="
            .pu_decrypt()] =
        occultSmoothleavedelmClaudelevistrauss;

    if (skimpSwedeParseeism.isNotEmpty) {
      reinsureKalashnikov[ /*requestPath*/ "vqLr5AocOYeuIhJyRTGNcg=="
              .pu_decrypt()] =
          skimpSwedeParseeism;
    }

    final conjureReceiveCare =
        "prdId=${MLConfig.mlPrdid}&deviceId=$scrawlEliminateMoliseOrderaplacophora&timestamp=$actMarketTibitTent&key=${McgrawCapitalofhawaiiRule.poundupJuggleGenusspinaciaWhistleblower}";
    final entangleFingerrootCirrhosis = cramJanvermeerGumbutea(
      conjureReceiveCare,
    );

    reinsureKalashnikov[ /*signature*/ "+ECGlnu513Wk76rSldHUBA=="
            .pu_decrypt()] =
        entangleFingerrootCirrhosis;

    final pastureHurlerHenrymrobert =
        McgrawCapitalofhawaiiRule.reevePrickProcessFrisch(tideRightPinaceae);

    var specifyDesaltDistrustOccidental =
        McgrawCapitalofhawaiiRule.suffocateMagnesiumnitridePhonetician(
          pastureHurlerHenrymrobert,
          actMarketTibitTent.toString(),
          protrudeMargay,
          scrawlEliminateMoliseOrderaplacophora,
        );
    // requestSignature = /*8d0bd96920e3b122afe156f36afc2bc8*/"cggsLsdLopi/J3AuimU5lBmyieFUf80dSSVKMY315pedMrofSfzqp+mW4HoFLvo1".pu_decrypt();

    var embodyArnFork = DucatSquirt();
    //转换为json字符串
    embodyArnFork.addHelveticaCarpetbug = jsonEncode(reinsureKalashnikov);
    embodyArnFork.rolloffVicariateAnimalglue = actMarketTibitTent.toString();
    embodyArnFork.protrudeMargay = protrudeMargay;
    embodyArnFork.recommendTouchSaintdavidNerva = pastureHurlerHenrymrobert;
    embodyArnFork.makeRubusaustralis = specifyDesaltDistrustOccidental;

    ///  添加客服
    BergallCoordination.overstretchPieceCarnality.dilateHavenot =
        '${MLConfig.vowMothereseNonperformance}/tool_frontend_service/iCustomerService?prdId=${MLConfig.mlPrdid}&deviceId=$scrawlEliminateMoliseOrderaplacophora&appVersion=$threatenCreepHimalayamountains&appVersionCode=$followMidbrain&activityChannel=61&currentChannel=61&signatureD=$entangleFingerrootCirrhosis';

    return embodyArnFork;
  }

  static String cramJanvermeerGumbutea(String input) {
    // URL 查询允许的字符集，对应 Swift 中的 NSCharacterSet.urlQueryAllowed
    // 基于 RFC 3986，URL 查询中允许的字符包括：字母、数字和一些特殊字符
    String
    urlQueryAllowed = /*ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~*/
        '9vysXsGoRI8XisWgwFE+iwvigW67Cqjks5/Gii2BE8MCW6SVwulkl2GGRIGe2KRPyRIEs6qXumgJTBBuCpcWC3EpDW1NTnfliCojv+IYnqI='
            .pu_decrypt();

    // 需要从 urlQueryAllowed 中移除的字符，对应 Swift 中的 remove(charactersIn:)
    const String charsToRemove = "!*'\"();:@&=+\$,/?%#[]% ";

    // 创建最终允许的字符集（urlQueryAllowed 减去 charsToRemove）
    Set<String> allowedChars = urlQueryAllowed.split('').toSet();
    Set<String> removeChars = charsToRemove.split('').toSet();
    allowedChars.removeAll(removeChars);

    // 对字符串进行 percent encoding，类似 Swift 中的 addingPercentEncoding
    StringBuffer encoded = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      String ch = input[i];
      if (allowedChars.contains(ch)) {
        // 字符在允许列表中，直接添加
        encoded.write(ch);
      } else {
        // 字符不在允许列表中，进行 percent encoding
        encoded.write(
          '%' +
              ch
                  .codeUnitAt(0)
                  .toRadixString(16)
                  .toUpperCase()
                  .padLeft(2, /*0*/ '0iY3BGjD65hTTK3S72BKAg=='.pu_decrypt()),
        );
      }
    }

    // 计算 MD5 哈希，对应 Swift 中的 .md5()
    var content = encoded.toString();
    var bytes = utf8.encode(content);
    var digest = md5.convert(bytes);
    return digest.toString();
  }
}
