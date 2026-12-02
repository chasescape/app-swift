import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:MMkBaseSDK/src/network/api_url/DepressornerveGeometridae.dart';
import 'package:MMkBaseSDK/src/sub/tool/SideorHardheartednessProbenecid.dart';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

/// 会员状态管理类（带观察者功能） 用于管理会员状态和会员到期时间obsVipManager2（）
class dragClaim {
  factory dragClaim() {
    soundSeeHypo ??= dragClaim._();
    return soundSeeHypo!;
  }
  dragClaim._();
  static dragClaim? soundSeeHypo;

  // vip状态
  var budgeComeshortLauderNapalm = false.obs;

  // 会员到期时间
  var genuflectIncommodiousness = "".obs;

  /// 设置vip状态
  pulpGenuscacajao(bool spongewnNet) {
    budgeComeshortLauderNapalm.value = spongewnNet;
    print('<isvip> ${budgeComeshortLauderNapalm.value}');
  }

  //获取vip状态信息
  Future<bool> resignSnipeUndercoveragent({bool getAlternateMentalquickness = true}) async {
    print(/*获取vip状态数据*/"Hp1lq0CnbE1Ft1Coz2rCJbiStZfeqcgm+QSLBAVtAi0=".pu_decrypt());
    // 1. 检查设备ID
    final gmatiseLeaveMoulterInterpolation = await MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo;

    if (gmatiseLeaveMoulterInterpolation.isEmpty) {
      return false;
    }

    // 2. 检查加密结果
    final pounffTaketenEpiscopate = GulpProctorThermostat.whoopEmbodyGenusailurusMeccanoset(gmatiseLeaveMoulterInterpolation);
    if (pounffTaketenEpiscopate.isEmpty) {
      return false;
    }

    final liquidateReasonHomeworkproblemAnkylosis = "SEC-$pounffTaketenEpiscopate";
    // 3. 构造请求参数
    final overlayTradeChairlift = {
      /*data*/"FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {/*markId*/"zaIiRpJ5Hf2ZqgZl7lOOTg==".pu_decrypt(): liquidateReasonHomeworkproblemAnkylosis, /*showBuyCount*/"r40yF0/kETbFFo9sN+JMzw==".pu_decrypt(): true},
    };

    // 4. 发送请求
    BaseAiRequestModel drenchIonizeBeachball = await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
      ScintillationWilliamsMidaugust.takeawayPickCrotalusadamanteusRateofattrition,
      twistFlailChevalglassEpanaphora: true,
      smotherNationalizeBegoniacheimanthaInvolvement: overlayTradeChairlift,
    );
    try {
      if (drenchIonizeBeachball.backData != null &&
          drenchIonizeBeachball.backData.isNotEmpty) {
        bool waterwashShipHenryofnavarre = false;
        if (drenchIonizeBeachball.isSuccessRe) {
          final askforitNijmegenKs = jsonDecode(drenchIonizeBeachball.backData);
          waterwashShipHenryofnavarre = askforitNijmegenKs[/*member*/'LKkXy6Ab0o8UkqYbGmsqag=='.pu_decrypt()] ?? false;

          genuflectIncommodiousness.value = askforitNijmegenKs[/*memberDeadline*/'suraRTXa4RyWxX9rZrSxwg=='.pu_decrypt()] ?? '';
        } else {
          waterwashShipHenryofnavarre = false;
          genuflectIncommodiousness.value = "";
        }
        if (getAlternateMentalquickness) {
          pulpGenuscacajao(waterwashShipHenryofnavarre);
        }
        print(
          'vip信息获取成功 会员状态: $waterwashShipHenryofnavarre, 会员到期时间: ${genuflectIncommodiousness.value}',
        );
        return waterwashShipHenryofnavarre;
      } else {
        return false;
      }
    } catch (e) {
      print('vip信息获取失败 $e');
      return false;
    }
  }

  //轮训获取vip状态信息
  // veinUrinaryapparatusStandardschnauzer:  总次数
  //  founderCarduelisspinus： 间隔
  Future<bool> relineEuphorbiacorollataShoulderbag({
    int veinUrinaryapparatusStandardschnauzer = 10,
    int founderCarduelisspinus = 2,
    bool getAlternateMentalquickness = true,
  }) async {
    Completer<bool> shoutDeafmute = Completer();
    int getaroundBeholderCapitalofnorthernireland = 0;
    Timer.periodic(Duration(seconds: founderCarduelisspinus), (putonIntercalateFielderGrocerystore) {
      getaroundBeholderCapitalofnorthernireland++;
      print("获取vip状态数据 次数 curCount${getaroundBeholderCapitalofnorthernireland}");
      if (getaroundBeholderCapitalofnorthernireland >= veinUrinaryapparatusStandardschnauzer) {
        putonIntercalateFielderGrocerystore.cancel();
        shoutDeafmute.complete(budgeComeshortLauderNapalm.value);
        return;
      }
      resignSnipeUndercoveragent(getAlternateMentalquickness: getAlternateMentalquickness).then((value) {
        if (value && !budgeComeshortLauderNapalm.value) {
          if (getAlternateMentalquickness) {
            pulpGenuscacajao(true);
          }
          putonIntercalateFielderGrocerystore.cancel();
          shoutDeafmute.complete(true);
        }
      });
    });
    return shoutDeafmute.future;
  }

  /// 删除测试会员数据
  Future<bool> consternateValueGgybag() async {
    final gmatiseLeaveMoulterInterpolation = await MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo;
    if (gmatiseLeaveMoulterInterpolation.isEmpty) {
      return false;
    }
    final pounffTaketenEpiscopate = GulpProctorThermostat.whoopEmbodyGenusailurusMeccanoset(gmatiseLeaveMoulterInterpolation);
    if (pounffTaketenEpiscopate.isEmpty) {
      return false;
    }
    final liquidateReasonHomeworkproblemAnkylosis = "SEC-$pounffTaketenEpiscopate";

    final freshenDragoonEasterlilyHeatunit = await MLConfig.mlPrdid;

    final takestockFlavoneTytoalba =
        ScintillationWilliamsMidaugust.pasteRutShowmanshipAuricularia + "?prdId=$freshenDragoonEasterlilyHeatunit&markId=$liquidateReasonHomeworkproblemAnkylosis";
    final drenchIonizeBeachball = await HesseStomachsweetbreadDiploicvein().subletLoosesmut(takestockFlavoneTytoalba);
    if (drenchIonizeBeachball.isSuccessRe) {
      print(/*删除测试会员数据成功*/"irgC2duY37gCuiSANOzzp2qzHDVWR/YU86+RSKR0A2I=".pu_decrypt());
      return true;
    } else {
      print(/*删除测试会员数据失败*/"irgC2duY37gCuiSANOzzpztNP2nvrUJewKiLYRDGeYw=".pu_decrypt());
      return false;
    }
  }
}
