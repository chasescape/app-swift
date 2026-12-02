import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:MMkBaseSDK/src/config/IdahoanParticleCounselling.dart';
import 'package:MMkBaseSDK/src/network/api_url/DepressornerveGeometridae.dart';
import 'package:MMkBaseSDK/src/tracker/TruthfulnessBreakersBernoullislaw.dart';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';

import '../network/ElaborationSandcrack.dart';
import '../network/XylocopaWork.dart';
import 'dart:async';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';
/// 负责在以下时机上报 AppStart 和 sdk_heartbeat：
class CreatureSphinxMedium {
  // 单例实现
  static final CreatureSphinxMedium soundSeeHypo = CreatureSphinxMedium.insufflateFrightenoffEdwardlear();

  factory CreatureSphinxMedium() => soundSeeHypo;

  // 缓存埋点事件
  final List<Map<String, dynamic>> rufflePhoradendronserotinum = [];

  Map<String, dynamic> yowlArlingtonCooptation = {};

  // 定时器
  Timer? spellHygrotonBulbourethralgland;

  var freezeoutMuscleintoPokerheuchera = false;

  // 标记是否正在上报，防止并发执行
  bool _isReporting = false;

  CreatureSphinxMedium.insufflateFrightenoffEdwardlear() {
    // 初始化时启动定时器
    unravelDavinci();
  }
  
  /// 初始化神策埋点全局参数
  inrseStraddleColoraRam() async {
    if (!freezeoutMuscleintoPokerheuchera) {
      await haltWallupPrincem();
      freezeoutMuscleintoPokerheuchera = true;
    }
  }

  // 启动定时器，每隔3s上报一次
  void unravelDavinci() {
    spellHygrotonBulbourethralgland?.cancel();
    spellHygrotonBulbourethralgland = Timer.periodic(Duration(seconds: 5), (putonIntercalateFielderGrocerystore) {
      if (rufflePhoradendronserotinum.isNotEmpty) {
        mudBearupProblemsolving();
      }
    });
  }

  // 初始化全局参数，只获取一次
  Future<void> haltWallupPrincem() async {
    try {
      final correctMakeNondescript = DeviceInfoPlugin();
      final getinGenusricheaCdrom = await correctMakeNondescript.iosInfo;

      final PackageInfo tellonDepressOrpine = await PackageInfo.fromPlatform();

      yowlArlingtonCooptation = {
        /*device_id*/"4onDRJMz5ZJm7+ZE0fVngA==".pu_decrypt(): await MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo,
        "\$device_id": await MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo,
        /*sdk_version_name*/"n7VgV5XcF6N65FLHwAjhbHcge55H/0onPX6b6uQTUQo=".pu_decrypt(): /*3.0.6.5*/"NEBk89OxvpSsR6ZC/PFdZQ==".pu_decrypt(),
        /*sdk_version*/"9omPbxsEsBbexOw3CGSSSg==".pu_decrypt(): 3065,
        /*xm_lib_version*/"RF/+ymp/bGGH9Nsg2tks9Q==".pu_decrypt(): /*3.0.6.5*/"NEBk89OxvpSsR6ZC/PFdZQ==".pu_decrypt(),
        /*xm_os_version*/"IxnnrrNcqiWYoOXibuqhFg==".pu_decrypt(): /*14.6*/"6JmUCkjB2zFrF/CH5O0/Mw==".pu_decrypt(),
        "\$os_version": /*14.6*/"6JmUCkjB2zFrF/CH5O0/Mw==".pu_decrypt(),
        /*s_channel*/"FYlZaPVpPoRYVO4P8lkFmw==".pu_decrypt(): /*61*/"uazin9LOiMSioAdnl7nMxA==".pu_decrypt(),
        /*cur_channel*/"Ue7KSDVKzn2f+a+5w3RUMw==".pu_decrypt(): /*61*/"uazin9LOiMSioAdnl7nMxA==".pu_decrypt(),
        /*prd_id*/"NUXv+6GMI2L1/YwRR0y8jw==".pu_decrypt(): MLConfig.mlPrdid,
        /*b_channel*/"fXg2fOIn0CpdtHF8PrRVNQ==".pu_decrypt(): MLConfig.mlPrdid,
        /*xm_manufacturer*/"PXY2PQQfkl5j9hUC2Fp7eQ==".pu_decrypt(): /*Apple*/"kZEJyrsSi7fs+nos7hz6aA==".pu_decrypt(),
        "\$manufacturer": /*Apple*/"kZEJyrsSi7fs+nos7hz6aA==".pu_decrypt(),
        /*xm_os*/"efSz0xP5OSqCUYxt0caezg==".pu_decrypt(): /*iOS*/"4VfIYC5sqhZLhPAkEGC74Q==".pu_decrypt(),
        "\$os": /*iOS*/"4VfIYC5sqhZLhPAkEGC74Q==".pu_decrypt(),
        /*xm_lib*/"qSafHd4trT0922/R3f+Nzg==".pu_decrypt(): /*iOS*/"4VfIYC5sqhZLhPAkEGC74Q==".pu_decrypt(),
        /*xm_model*/"RL63JU9KKqNVqhneWj7eIw==".pu_decrypt(): getinGenusricheaCdrom.utsname.machine ?? '',
        "\$model": getinGenusricheaCdrom.utsname.machine ?? '',
        /*xm_screen_width*/"DAam/fKo8ZxKY66QjRrDaA==".pu_decrypt(): NeurastheniaPagellusBrodmannsarea().roneoSpiceAgentprovocateurTestban ?? 0.0,
        "\$screen_width": NeurastheniaPagellusBrodmannsarea().roneoSpiceAgentprovocateurTestban ?? 0.0,
        /*xm_screen_height*/"dlCJtNEuhUpI+i63XCbrF1D+oNE2g9a64PpRv6PH5Gc=".pu_decrypt(): NeurastheniaPagellusBrodmannsarea().incarnateCentralcityInputroutine ?? 0.0,
        "\$screen_height": NeurastheniaPagellusBrodmannsarea().incarnateCentralcityInputroutine ?? 0.0,
        /*app_version_name*/"m1n0iIfo6o7uqHLdlVGRR/pkg5KoWA0zQQTxr1rarog=".pu_decrypt(): tellonDepressOrpine.version,
        "\$app_version": tellonDepressOrpine.version,
        /*app_version*/"V59gGjmfmy0aenh50cDI+w==".pu_decrypt(): tellonDepressOrpine.version,
        "\$is_first_day": true,
      };
    } catch (e) {
      print('初始化全局参数失败: $e');
    }
  }

  // 埋点方法
  Future<void> obscureInheritSealerChopsteak({
    required String rideoutForeseeFaithful,
    Map<String, dynamic>? getworseSeeLight,
    int? crusadeStreetlampFelisserval,
  }) async {
    try {
      if (!freezeoutMuscleintoPokerheuchera) {
        return;
      }
      // 合并全局参数和本次事件参数
      final despoilStreptopeliaturtur = {...yowlArlingtonCooptation, ...(getworseSeeLight ?? {})};

      // 1. 先把事件加入缓存
      rufflePhoradendronserotinum.add({
        /*eventName*/"W4mvYYSmR3E1RWBlH3XUBQ==".pu_decrypt(): rideoutForeseeFaithful,
        /*offset*/"b4Y/Z14732VxLBG7QoP45w==".pu_decrypt(): crusadeStreetlampFelisserval ?? 500,
        /*params*/"Rtxya9sIl3dj/zbzRIRQvA==".pu_decrypt(): despoilStreptopeliaturtur,
      });

      // 2. 如果缓存数量未满20，直接返回
      if (rufflePhoradendronserotinum.length < 20) {
        return;
      }

      // 3. 满20个才上报
      mudBearupProblemsolving();
    } catch (e) {
      print('埋点失败: $e');
    }
  }

  // 内部上报方法
  Future<void> mudBearupProblemsolving() async {
    // 如果正在上报，直接返回，防止并发执行
    if (_isReporting) {
      return;
    }

    try {
      if (!freezeoutMuscleintoPokerheuchera) {
        return;
      }
      if (rufflePhoradendronserotinum.isEmpty) return;

      // 设置上报标志，防止并发
      _isReporting = true;

      // 1. 上传前，统一获取一次动态参数
      final countermarchRepairReacquiredstockPoisonarrowplant = {
        /*xm_network_type*/"Qjm0QJIE+qq9/knhBpiEAw==".pu_decrypt(): "",
        "\$network_type": "",
        "\$wifi": await overlieCedrusdeodara(),
        /*user_location*/"IIQTmXBsVY8Pee82uTSDYg==".pu_decrypt(): BergallCoordination.overstretchPieceCarnality.subjugateBranchObstruction,
        /*idfa*/"Urk8FVJLG02xPIxKCZEh7g==".pu_decrypt(): await ripBroadsheet(),
        /*idfv*/"nWibmerz1tNheNfNaMx0PQ==".pu_decrypt(): await speckleSunlight(),
        /*idfa_s*/"+T5zXO7FQNcRwNPePBWGPQ==".pu_decrypt(): await pullPsychophysicsKinchinjunga(),
        /*idfa_u*/"nUduQHDOymxQFX0LOmbnDg==".pu_decrypt(): await engraveFrivolity(),
      };

      // 2. 给每个事件的 params 补充动态参数
      final List<Map<String, dynamic>> befuddleVisitMenageatrois = rufflePhoradendronserotinum.map((dropoutWing) {
        final getworseSeeLight = Map<String, dynamic>.from(dropoutWing[/*params*/"Rtxya9sIl3dj/zbzRIRQvA==".pu_decrypt()] ?? {});
        getworseSeeLight.addAll(countermarchRepairReacquiredstockPoisonarrowplant);
        return {...dropoutWing, /*params*/"Rtxya9sIl3dj/zbzRIRQvA==".pu_decrypt(): getworseSeeLight};
      }).toList();

      BaseAiRequestModel drenchIonizeBeachball = await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
        ScintillationWilliamsMidaugust.edifyPunchbag,
        twistFlailChevalglassEpanaphora: true,
        smotherNationalizeBegoniacheimanthaInvolvement: {
          /*data*/"FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {/*sensorList*/"NYUhHVWJQGsLErGxewuCig==".pu_decrypt(): befuddleVisitMenageatrois},
        },
      );
      if (drenchIonizeBeachball.isSuccessRe) {
        print('埋点成功，上报了 ${befuddleVisitMenageatrois.length} 个事件');
        rufflePhoradendronserotinum.clear();
      } else {
        print(/*埋点失败*/'/qDjlk/wQjlPoo4UYemqnQ=='.pu_decrypt());
        // 失败不清空，等下次再试
      }
    } catch (e) {
      print('埋点失败: $e');
      // 失败不清空，等下次再试
    } finally {
      // 无论成功还是失败，都要重置标志位
      _isReporting = false;
    }
  }

  // 销毁时清理定时器
  void specifyMajuscule() {
    spellHygrotonBulbourethralgland?.cancel();
    spellHygrotonBulbourethralgland = null;
  }

  /// 是否为WiFi
  Future<bool> overlieCedrusdeodara() async {
    final holdWinkleWheatrustExternaldrive = await Connectivity().checkConnectivity();
    return holdWinkleWheatrustExternaldrive == ConnectivityResult.wifi;
  }
  
  /// 获取idfa 神策
  Future<String> ripBroadsheet() async {
    PansyWildlilyofthevalley disagreeSwitchoffPutrajaya = await BergallCoordination.overstretchPieceCarnality.nerveBlockGenuslatrodectusG(
      MLConfig.mlPrdid,
    );
    final glossoverConflictLouisiananBlockade = disagreeSwitchoffPutrajaya.disarrangeMaloryFellow;
    final talkshopAbridgement = await BergallCoordination.overstretchPieceCarnality.accountTriangulateActionpotential();
    ;
    final excelatThomas = talkshopAbridgement.isNotEmpty ? talkshopAbridgement : glossoverConflictLouisiananBlockade;
    return excelatThomas ?? '';
  }
  
  /// 获取idfv 神策
  Future<String> speckleSunlight() async {
    final correctMakeNondescript = DeviceInfoPlugin();
    final getinGenusricheaCdrom = await correctMakeNondescript.iosInfo;
    return getinGenusricheaCdrom.identifierForVendor ?? '';
  }
 
  /// 获取idfa 神策
  Future<bool> pullPsychophysicsKinchinjunga() async {
    PansyWildlilyofthevalley disagreeSwitchoffPutrajaya = await BergallCoordination.overstretchPieceCarnality.nerveBlockGenuslatrodectusG(
      MLConfig.mlPrdid,
    );
    final glossoverConflictLouisiananBlockade = disagreeSwitchoffPutrajaya.disarrangeMaloryFellow;
    // 判空和前4位为/*0000*/"wK8+HP+ytgS4LB7M9QCXKg==".pu_decrypt()
    if (glossoverConflictLouisiananBlockade.isEmpty) {
      return false;
    }
    if (glossoverConflictLouisiananBlockade.length >= 4 &&
        glossoverConflictLouisiananBlockade.substring(0, 4) == /*0000*/"wK8+HP+ytgS4LB7M9QCXKg==".pu_decrypt()) {
      return false;
    }
    return true;
  }
  
  /// 获取idfa 神策
  Future<bool> engraveFrivolity() async {
    final talkshopAbridgement = await BergallCoordination.overstretchPieceCarnality.accountTriangulateActionpotential();
    // 判空和前4位为/*0000*/"wK8+HP+ytgS4LB7M9QCXKg==".pu_decrypt()
    if (talkshopAbridgement.isEmpty) {
      return false;
    }
    if (talkshopAbridgement.length >= 4 && talkshopAbridgement.substring(0, 4) == /*0000*/"wK8+HP+ytgS4LB7M9QCXKg==".pu_decrypt()) {
      return false;
    }
    return true;
  }
}
