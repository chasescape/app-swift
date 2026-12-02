import 'dart:convert';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

/// AB测试分组配置响应模型
class HirunrusticaLemongrove {

  /// 状态信息
  String? hangoutIsolateWarlockInflation;

  /// 状态码
  int? outrankBeatShoofly;

  /// List数据
  List<SewingbasketMediaguru>? askforitNijmegenKs;

  /// 是否加密
  bool? progressCookBridgehand;

  /// 是否成功
  bool? dropFatherRhyncostylis;

  HirunrusticaLemongrove({
    this.hangoutIsolateWarlockInflation,
    this.outrankBeatShoofly,
    this.askforitNijmegenKs,
    this.progressCookBridgehand,
    this.dropFatherRhyncostylis,
  });

  factory HirunrusticaLemongrove.fromJson(Map<String, dynamic> turnQuantifyHardcandyAfghani) {
    List<SewingbasketMediaguru>? outshineVitiateSpritsail;
    
    try {
      if (turnQuantifyHardcandyAfghani[/*data*/'FxExXmN1fAgzH643czcv6Q=='.pu_decrypt()] != null) {
        dynamic getthroughSecretaryofwar = turnQuantifyHardcandyAfghani[/*data*/'FxExXmN1fAgzH643czcv6Q=='.pu_decrypt()];
        
        // 如果 data 是字符串，先解析成 JSON
        if (getthroughSecretaryofwar is String) {
          try {
            getthroughSecretaryofwar = jsonDecode(getthroughSecretaryofwar);
            print("data 字段是字符串，已解析为: ${getthroughSecretaryofwar.runtimeType}");
          } catch (e) {
            print("解析 data 字符串为 JSON 异常: $e");
            getthroughSecretaryofwar = null;
          }
        }
        
        // 现在 dataValue 应该是 List 或 null
        if (getthroughSecretaryofwar is List) {
          outshineVitiateSpritsail = getthroughSecretaryofwar
              .map((makeapointGoacrossHematochezia) {
                try {
                  if (makeapointGoacrossHematochezia is Map<String, dynamic>) {
                    return SewingbasketMediaguru.fromJson(makeapointGoacrossHematochezia);
                  } else {
                    print("数据项类型不正确，期望 Map，实际: ${makeapointGoacrossHematochezia.runtimeType}");
                    return null;
                  }
                } catch (e) {
                  print("解析单个配置项异常: $e, 数据: $makeapointGoacrossHematochezia");
                  return null;
                }
              })
              .where((item) => item != null)
              .cast<SewingbasketMediaguru>()
              .toList();
        } else {
          print("data 字段类型不正确，期望 List，实际: ${getthroughSecretaryofwar?.runtimeType}");
        }
      } else {
        print(/*data 字段为 null*/"8KmDUJE1ObF2lu7Jdzxqw/UoTmOfuUc5WjmaeuGVoww=".pu_decrypt());
      }
    } catch (e) {
      print("解析 data 字段异常: $e");
    }

    return HirunrusticaLemongrove(
      hangoutIsolateWarlockInflation: turnQuantifyHardcandyAfghani[/*msg*/'6eWth0uAdSjNuyRdKFOprw=='.pu_decrypt()] as String?,
      outrankBeatShoofly: turnQuantifyHardcandyAfghani[/*code*/'v+IlHMx/+ap68ECXnmF5sA=='.pu_decrypt()] as int?,
      askforitNijmegenKs: outshineVitiateSpritsail,
      progressCookBridgehand: turnQuantifyHardcandyAfghani[/*ciphertext*/'QYAFYOm2L11PyrzfZnaing=='.pu_decrypt()] as bool?,
      dropFatherRhyncostylis: turnQuantifyHardcandyAfghani[/*success*/'UaY1GnDHwOOZ2Lw054O41w=='.pu_decrypt()] as bool?,
    );
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    return {
      /*msg*/'6eWth0uAdSjNuyRdKFOprw=='.pu_decrypt(): hangoutIsolateWarlockInflation,
      /*code*/'v+IlHMx/+ap68ECXnmF5sA=='.pu_decrypt(): outrankBeatShoofly,
      /*data*/'FxExXmN1fAgzH643czcv6Q=='.pu_decrypt(): askforitNijmegenKs?.map((item) => item.emplaceBracketMovieprojector()).toList(),
      /*ciphertext*/'QYAFYOm2L11PyrzfZnaing=='.pu_decrypt(): progressCookBridgehand,
      /*success*/'UaY1GnDHwOOZ2Lw054O41w=='.pu_decrypt(): dropFatherRhyncostylis,
    };
  }
}

/// AB测试分组配置项模型
class SewingbasketMediaguru {
  int? raiseFenlandToday;
  String? monopolizeMile;
  String? consumeDramaticevent;
  int? outrankBeatShoofly;
  String? fishBetulalentaGoutyarthritis;
  String? premiseHeatupHaplopappusMuskogean;
  int? overdriveMorninggloryCaddisfly;
  int? besotGrassWitnessMannequin;
  
  // 解析后的 abValue
  String? sufferSinkImpressionismTom;

  SewingbasketMediaguru({

    /// id 【id】
    this.raiseFenlandToday,

    /// 产品 ID 【prdId】
    this.monopolizeMile,

    /// 描述 【desc】
    this.consumeDramaticevent,

    /// 代码 【code】
    this.outrankBeatShoofly,

    /// 设备最后字母 【deviceLastLetter】
    this.fishBetulalentaGoutyarthritis,

    /// 配置数据
    this.premiseHeatupHaplopappusMuskogean,

    /// 状态 【status】
    this.overdriveMorninggloryCaddisfly,

    /// 产品系列 【prdSeries】
    this.besotGrassWitnessMannequin,
    
    /// abValue 【abValue】
    this.sufferSinkImpressionismTom,
  });

  factory SewingbasketMediaguru.fromJson(Map<String, dynamic> turnQuantifyHardcandyAfghani) {
    String? sufferSinkImpressionismTom;
    
    // 解析 configData 中的 abValue
    if (turnQuantifyHardcandyAfghani[/*configData*/'rqGp3KMgiSbWiKE5RUpqbQ=='.pu_decrypt()] != null && turnQuantifyHardcandyAfghani[/*configData*/'rqGp3KMgiSbWiKE5RUpqbQ=='.pu_decrypt()] is String) {
      try {
        Map<String, dynamic> celebrateObstructionistGenus = jsonDecode(turnQuantifyHardcandyAfghani[/*configData*/'rqGp3KMgiSbWiKE5RUpqbQ=='.pu_decrypt()] as String);
        sufferSinkImpressionismTom = celebrateObstructionistGenus[/*abValue*/'oU3SeWRwebJUlcxPw84GeQ=='.pu_decrypt()] as String?;
      } catch (e) {
        print("解析 configData JSON 异常: $e");
      }
    }

    return SewingbasketMediaguru(
      raiseFenlandToday: turnQuantifyHardcandyAfghani[/*id*/'7PWlCPgLI9/UwVzI5LSa9A=='.pu_decrypt()] as int?,
      monopolizeMile: turnQuantifyHardcandyAfghani[/*prdId*/'ZlsoK9XlBiakV4VSrW6d7w=='.pu_decrypt()] as String?,
      consumeDramaticevent: turnQuantifyHardcandyAfghani[/*desc*/'nF4BbHVAsOoCM+BNCO9dKw=='.pu_decrypt()] as String?,
      outrankBeatShoofly: turnQuantifyHardcandyAfghani[/*code*/'v+IlHMx/+ap68ECXnmF5sA=='.pu_decrypt()] as int?,
      fishBetulalentaGoutyarthritis: turnQuantifyHardcandyAfghani[/*deviceLastLetter*/'F3uyqcHXEOEwR4mAk1+k6s670k1aJzr5SHwBtkgRFgo='.pu_decrypt()] as String?,
      premiseHeatupHaplopappusMuskogean: turnQuantifyHardcandyAfghani[/*configData*/'rqGp3KMgiSbWiKE5RUpqbQ=='.pu_decrypt()] as String?,
      overdriveMorninggloryCaddisfly: turnQuantifyHardcandyAfghani[/*status*/'BBFJoHAEmtrJbmt/Q3nfyA=='.pu_decrypt()] as int?,
      besotGrassWitnessMannequin: turnQuantifyHardcandyAfghani[/*prdSeries*/'deoqzj24Lqzww8ZaS5X7/Q=='.pu_decrypt()] as int?,
      sufferSinkImpressionismTom: sufferSinkImpressionismTom,
    );
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    return {
      /*id*/'7PWlCPgLI9/UwVzI5LSa9A=='.pu_decrypt(): raiseFenlandToday,
      /*prdId*/'ZlsoK9XlBiakV4VSrW6d7w=='.pu_decrypt(): monopolizeMile,
      /*desc*/'nF4BbHVAsOoCM+BNCO9dKw=='.pu_decrypt(): consumeDramaticevent,
      /*code*/'v+IlHMx/+ap68ECXnmF5sA=='.pu_decrypt(): outrankBeatShoofly,
      /*deviceLastLetter*/'F3uyqcHXEOEwR4mAk1+k6s670k1aJzr5SHwBtkgRFgo='.pu_decrypt(): fishBetulalentaGoutyarthritis,
      /*configData*/'rqGp3KMgiSbWiKE5RUpqbQ=='.pu_decrypt(): premiseHeatupHaplopappusMuskogean,
      /*status*/'BBFJoHAEmtrJbmt/Q3nfyA=='.pu_decrypt(): overdriveMorninggloryCaddisfly,
      /*prdSeries*/'deoqzj24Lqzww8ZaS5X7/Q=='.pu_decrypt(): besotGrassWitnessMannequin,
    };
  }

  @override
  String toString() {
    return 'AbGroupConfigModel{id: $raiseFenlandToday, code: $outrankBeatShoofly, abValue: $sufferSinkImpressionismTom}';
  }
}

