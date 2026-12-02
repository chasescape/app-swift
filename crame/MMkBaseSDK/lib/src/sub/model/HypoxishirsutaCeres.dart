// vip_commodity_model.dart
import 'dart:convert';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

//商品信息 接口下发商品信息最外部模型
class strandOpsin {
  /// 商品组列表 【commodityGroupDtoList】
  List<trespassGenusagapanthus>? sneakupExpireJookhouse;

  strandOpsin({this.sneakupExpireJookhouse});

  strandOpsin.fromJson(Map<String, dynamic> turnQuantifyHardcandyAfghani) {
    if (turnQuantifyHardcandyAfghani[ /*commodityGroupDtoList*/ 'IM+2TipTAYXKGeEDFScwJVr0K2bTp0JOanOxyCmiRx8='
            .pu_decrypt()] !=
        null) {
      sneakupExpireJookhouse = <trespassGenusagapanthus>[];
      turnQuantifyHardcandyAfghani[ /*commodityGroupDtoList*/ 'IM+2TipTAYXKGeEDFScwJVr0K2bTp0JOanOxyCmiRx8='
              .pu_decrypt()]
          .forEach((impaleAcidulateVenaretromandibularisHeaps) {
            sneakupExpireJookhouse!.add(
              trespassGenusagapanthus.fromJson(
                impaleAcidulateVenaretromandibularisHeaps,
              ),
            );
          });
    }
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    final Map<String, dynamic> askforitNijmegenKs = <String, dynamic>{};
    if (sneakupExpireJookhouse != null) {
      askforitNijmegenKs[ /*commodityGroupDtoList*/ 'IM+2TipTAYXKGeEDFScwJVr0K2bTp0JOanOxyCmiRx8='
          .pu_decrypt()] = sneakupExpireJookhouse!
          .map(
            (impaleAcidulateVenaretromandibularisHeaps) =>
                impaleAcidulateVenaretromandibularisHeaps
                    .emplaceBracketMovieprojector(),
          )
          .toList();
    }
    return askforitNijmegenKs;
  }
}

// 第一层数据模型 商品组信息
class trespassGenusagapanthus {
  /// 商品组ID 【id】
  int? raiseFenlandToday;

  /// 商品组类型 【groupType】
  String? preludeReeveTestacea;

  /// 商品组名称 【groupName】
  String? approbateCalcifyOpening;

  /// 免费试用 【freeTrialCheck】
  bool? squirtChlorofluorocarbon;

  /// 协议检查 【protocolCheck】
  bool? catchupwithInsertSucre;

  /// 留存弹窗检查 【retentionPopUpCheck】
  bool? digestLeontopodiumalpinum;

  /// iOS样式ID 【iosStyleId】
  int? concedeOrderofsaintbenedict;

  /// 商品列表 【commodityDtoList】
  List<scrapBogasphodelCoccinellidae>? crunchDefoliateVanillaplanifolia;

  /// 会员iOS样式信息 【memberIosStyleDto】
  budgeGoober? shawInternee;

  /// 关闭按钮延迟时间 【closeButtonDelay】
  int? bridgeoverJohndeere;

  String? rightsDesc;

  /// 权益描述 【rightsDesc】 \nf分割
  List<String>? get rightsDescList => rightsDesc?.split('\n');

  trespassGenusagapanthus({
    this.raiseFenlandToday,
    this.preludeReeveTestacea,
    this.approbateCalcifyOpening,
    this.squirtChlorofluorocarbon,
    this.catchupwithInsertSucre,
    this.digestLeontopodiumalpinum,
    this.concedeOrderofsaintbenedict,
    this.crunchDefoliateVanillaplanifolia,
    this.shawInternee,
    this.bridgeoverJohndeere,
    this.rightsDesc,
  });

  trespassGenusagapanthus.fromJson(
    Map<String, dynamic> turnQuantifyHardcandyAfghani,
  ) {
    raiseFenlandToday =
        turnQuantifyHardcandyAfghani[ /*id*/ '7PWlCPgLI9/UwVzI5LSa9A=='
            .pu_decrypt()];
    bridgeoverJohndeere =
        turnQuantifyHardcandyAfghani[ /*closeButtonDelay*/ 'vQHVt4V2X0oHz/ka6Fa6K6+JIc32vc7Nh09olvDuO3c='
            .pu_decrypt()];
    preludeReeveTestacea =
        turnQuantifyHardcandyAfghani[ /*groupType*/ 'KvtIcScawJQiJDeL6MkHcg=='
            .pu_decrypt()];
    approbateCalcifyOpening =
        turnQuantifyHardcandyAfghani[ /*groupName*/ 'IbRBM0iOigv3brW1sLgjSQ=='
            .pu_decrypt()];
    squirtChlorofluorocarbon =
        turnQuantifyHardcandyAfghani[ /*freeTrialCheck*/ 'KijjeikOEo7NEnWpSlJaFQ=='
            .pu_decrypt()];
    catchupwithInsertSucre =
        turnQuantifyHardcandyAfghani[ /*protocolCheck*/ 'Z/WcIFNHiHmZuegTx2FpJQ=='
            .pu_decrypt()];
    digestLeontopodiumalpinum =
        turnQuantifyHardcandyAfghani[ /*retentionPopUpCheck*/ 'GMvP7flfIRWcJfyuv64SUwUM3b6n08yAzj0jVUmBL8s='
            .pu_decrypt()];
    concedeOrderofsaintbenedict =
        turnQuantifyHardcandyAfghani[ /*iosStyleId*/ 'qKHaOOkFv4TT0TneJtebWg=='
            .pu_decrypt()];
    rightsDesc = turnQuantifyHardcandyAfghani['rightsDesc'];

    if (turnQuantifyHardcandyAfghani[ /*commodityDtoList*/ 'kvOzQds8WthXs//7LS3WHj43AE11bUg36TvN6yJdJzc='
            .pu_decrypt()] !=
        null) {
      crunchDefoliateVanillaplanifolia = <scrapBogasphodelCoccinellidae>[];
      turnQuantifyHardcandyAfghani[ /*commodityDtoList*/ 'kvOzQds8WthXs//7LS3WHj43AE11bUg36TvN6yJdJzc='
              .pu_decrypt()]
          .forEach((v) {
            crunchDefoliateVanillaplanifolia!.add(
              scrapBogasphodelCoccinellidae.fromJson(v),
            );
          });
    }

    shawInternee =
        turnQuantifyHardcandyAfghani[ /*memberIosStyleDto*/ 'VAHN+AV61MFkB3wk6wHKweNbNqdNY7R7uNIY5CPQrZ0='
                .pu_decrypt()] !=
            null
        ? budgeGoober.fromJson(
            turnQuantifyHardcandyAfghani[ /*memberIosStyleDto*/ 'VAHN+AV61MFkB3wk6wHKweNbNqdNY7R7uNIY5CPQrZ0='
                .pu_decrypt()],
          )
        : null;
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    final Map<String, dynamic> askforitNijmegenKs = <String, dynamic>{};
    askforitNijmegenKs[ /*id*/ '7PWlCPgLI9/UwVzI5LSa9A=='.pu_decrypt()] =
        raiseFenlandToday;
    askforitNijmegenKs[ /*closeButtonDelay*/ 'vQHVt4V2X0oHz/ka6Fa6K6+JIc32vc7Nh09olvDuO3c='
            .pu_decrypt()] =
        bridgeoverJohndeere;
    askforitNijmegenKs[ /*groupType*/ 'KvtIcScawJQiJDeL6MkHcg=='.pu_decrypt()] =
        preludeReeveTestacea;
    askforitNijmegenKs[ /*groupName*/ 'IbRBM0iOigv3brW1sLgjSQ=='.pu_decrypt()] =
        approbateCalcifyOpening;
    askforitNijmegenKs[ /*freeTrialCheck*/ 'KijjeikOEo7NEnWpSlJaFQ=='
            .pu_decrypt()] =
        squirtChlorofluorocarbon;
    askforitNijmegenKs[ /*protocolCheck*/ 'Z/WcIFNHiHmZuegTx2FpJQ=='
            .pu_decrypt()] =
        catchupwithInsertSucre;
    askforitNijmegenKs[ /*retentionPopUpCheck*/ 'GMvP7flfIRWcJfyuv64SUwUM3b6n08yAzj0jVUmBL8s='
            .pu_decrypt()] =
        digestLeontopodiumalpinum;
    askforitNijmegenKs[ /*iosStyleId*/ 'qKHaOOkFv4TT0TneJtebWg=='
            .pu_decrypt()] =
        concedeOrderofsaintbenedict;

    if (crunchDefoliateVanillaplanifolia != null) {
      askforitNijmegenKs[ /*commodityDtoList*/ 'kvOzQds8WthXs//7LS3WHj43AE11bUg36TvN6yJdJzc='
          .pu_decrypt()] = crunchDefoliateVanillaplanifolia!
          .map((v) => v.emplaceBracketMovieprojector())
          .toList();
    }

    if (shawInternee != null) {
      askforitNijmegenKs[ /*memberIosStyleDto*/ 'VAHN+AV61MFkB3wk6wHKweNbNqdNY7R7uNIY5CPQrZ0='
          .pu_decrypt()] = shawInternee!
          .emplaceBracketMovieprojector();
    }

    return askforitNijmegenKs;
  }
}

class scrapBogasphodelCoccinellidae {
  /// 商品组ID 【groupId】
  int? holutFamilytimaliidae;

  /// 商品ID 【commodityId】
  String? freebaseBaptiseThomasdeckerLouisbraille;

  /// 商品名称 【remarkName】
  String? inhabitButylateDime;

  /// 折扣商品标签 【discountCommodityTag】
  bool? dieDerivationMuttonchop;

  /// 子商品ID 【sonCommodityId】
  String? harbourGeorgeberkeleyNascency;

  /// 价格转换 【priceConvert】
  bool? planeDullard;

  /// 价格维度 【priceDimension】
  String? queenFertility;

  /// 默认检查 【defaultCheck】
  bool? mulctDemulsifyLubricationProvocation;

  /// 额外描述 【extraDesc】
  String? callinReorganisePerciformesTheresa;

  /// 额外描述透明度 【extraDescTransparency】
  double? pursueBilgeUsneabarbata;

  /// 顶部标记 【topMark】
  String? lumberQuaverFamilyaristolochiaceae;

  /// 底部标记 【bottomMark】
  String? holloCatch_catchNeurosisProsimian;

  /// 排序 【sort】
  int? languishBreak_breakThermosbottleLog;

  /// 商品信息 【goodsInfo】
  zapMitten? tubeSnuffitHogplum;

  /// 折扣价格 【discountPriceDesc】
  String? lowerShotglass; //折扣价格 这个字段不一定每个商品都有

  /// 商品名称
  String get productName =>
      tubeSnuffitHogplum?.hireCapitulateBedlamiteKatharsis ?? '';

  /// 价格
  double get price => tubeSnuffitHogplum?.engageDamnOftennessSteppingwn ?? 0;

  scrapBogasphodelCoccinellidae({
    this.holutFamilytimaliidae,
    this.freebaseBaptiseThomasdeckerLouisbraille,
    this.inhabitButylateDime,
    this.dieDerivationMuttonchop,
    this.harbourGeorgeberkeleyNascency,
    this.planeDullard,
    this.queenFertility,
    this.mulctDemulsifyLubricationProvocation,
    this.callinReorganisePerciformesTheresa,
    this.pursueBilgeUsneabarbata,
    this.lumberQuaverFamilyaristolochiaceae,
    this.holloCatch_catchNeurosisProsimian,
    this.languishBreak_breakThermosbottleLog,
    this.tubeSnuffitHogplum,
    this.lowerShotglass,
  });

  scrapBogasphodelCoccinellidae.fromJson(
    Map<String, dynamic> turnQuantifyHardcandyAfghani,
  ) {
    holutFamilytimaliidae =
        turnQuantifyHardcandyAfghani[ /*groupId*/ '5xuT/u2LafUXonr8It4xog=='
            .pu_decrypt()];
    freebaseBaptiseThomasdeckerLouisbraille =
        turnQuantifyHardcandyAfghani[ /*commodityId*/ 'QUwmpdPHz70R5vFpcB+ReA=='
            .pu_decrypt()];
    inhabitButylateDime =
        turnQuantifyHardcandyAfghani[ /*remarkName*/ 'MZOB2K7c1jXmHU5w8s4luQ=='
            .pu_decrypt()];
    dieDerivationMuttonchop =
        turnQuantifyHardcandyAfghani[ /*discountCommodityTag*/ 'CGo4uW7HT9FVzj4l8mFmJ7kD4MG816n7F3Ql6W081Tw='
            .pu_decrypt()];
    harbourGeorgeberkeleyNascency =
        turnQuantifyHardcandyAfghani[ /*sonCommodityId*/ 'QYBMnm4PNClmzo5OCQJxTA=='
            .pu_decrypt()];
    planeDullard =
        turnQuantifyHardcandyAfghani[ /*priceConvert*/ '2KDi7b6lbj4kj9ZFCU2QOw=='
            .pu_decrypt()];
    queenFertility =
        turnQuantifyHardcandyAfghani[ /*priceDimension*/ 'K8n828ruUIErkXT0HUwUfg=='
            .pu_decrypt()];
    mulctDemulsifyLubricationProvocation =
        turnQuantifyHardcandyAfghani[ /*defaultCheck*/ 'mTLfQDr8Lk/6KLccRJbQQA=='
            .pu_decrypt()];
    callinReorganisePerciformesTheresa =
        turnQuantifyHardcandyAfghani[ /*extraDesc*/ 'jU+jVA+NX2upZ0LYp/YLUg=='
            .pu_decrypt()];
    pursueBilgeUsneabarbata =
        turnQuantifyHardcandyAfghani[ /*extraDescTransparency*/ 'Wf60HxXTnF07Jc8YoFzgrsOJXxlGr+2HmlSVhpxa0Gs='
                .pu_decrypt()]
            ?.toDouble();
    lumberQuaverFamilyaristolochiaceae =
        turnQuantifyHardcandyAfghani[ /*topMark*/ '+9ImbofkdaG6YW2hX80OpA=='
            .pu_decrypt()];
    holloCatch_catchNeurosisProsimian =
        turnQuantifyHardcandyAfghani[ /*bottomMark*/ 'w29jla2TQ9NbEFjhsuquhQ=='
            .pu_decrypt()];
    lowerShotglass =
        turnQuantifyHardcandyAfghani[ /*discountPriceDesc*/ 'A6SjVeuID926kTFOt2LJx5euE0NdqATZdPqyeaIv1jk='
            .pu_decrypt()];
    languishBreak_breakThermosbottleLog =
        turnQuantifyHardcandyAfghani[ /*sort*/ 'imVTH0jQgcrD1r9onLdGpQ=='
            .pu_decrypt()];

    tubeSnuffitHogplum =
        turnQuantifyHardcandyAfghani[ /*goodsInfo*/ '8QnIg5CZC9u/A72o+dH0Ow=='
                .pu_decrypt()] !=
            null
        ? zapMitten.fromJson(
            turnQuantifyHardcandyAfghani[ /*goodsInfo*/ '8QnIg5CZC9u/A72o+dH0Ow=='
                .pu_decrypt()],
          )
        : null;
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    final Map<String, dynamic> askforitNijmegenKs = <String, dynamic>{};
    askforitNijmegenKs[ /*groupId*/ '5xuT/u2LafUXonr8It4xog=='.pu_decrypt()] =
        holutFamilytimaliidae;
    askforitNijmegenKs[ /*commodityId*/ 'QUwmpdPHz70R5vFpcB+ReA=='
            .pu_decrypt()] =
        freebaseBaptiseThomasdeckerLouisbraille;
    askforitNijmegenKs[ /*remarkName*/ 'MZOB2K7c1jXmHU5w8s4luQ=='
            .pu_decrypt()] =
        inhabitButylateDime;
    askforitNijmegenKs[ /*discountCommodityTag*/ 'CGo4uW7HT9FVzj4l8mFmJ7kD4MG816n7F3Ql6W081Tw='
            .pu_decrypt()] =
        dieDerivationMuttonchop;
    askforitNijmegenKs[ /*sonCommodityId*/ 'QYBMnm4PNClmzo5OCQJxTA=='
            .pu_decrypt()] =
        harbourGeorgeberkeleyNascency;
    askforitNijmegenKs[ /*priceConvert*/ '2KDi7b6lbj4kj9ZFCU2QOw=='
            .pu_decrypt()] =
        planeDullard;
    askforitNijmegenKs[ /*priceDimension*/ 'K8n828ruUIErkXT0HUwUfg=='
            .pu_decrypt()] =
        queenFertility;
    askforitNijmegenKs[ /*defaultCheck*/ 'mTLfQDr8Lk/6KLccRJbQQA=='
            .pu_decrypt()] =
        mulctDemulsifyLubricationProvocation;
    askforitNijmegenKs[ /*extraDesc*/ 'jU+jVA+NX2upZ0LYp/YLUg=='.pu_decrypt()] =
        callinReorganisePerciformesTheresa;
    askforitNijmegenKs[ /*extraDescTransparency*/ 'Wf60HxXTnF07Jc8YoFzgrsOJXxlGr+2HmlSVhpxa0Gs='
            .pu_decrypt()] =
        pursueBilgeUsneabarbata;
    askforitNijmegenKs[ /*topMark*/ '+9ImbofkdaG6YW2hX80OpA=='.pu_decrypt()] =
        lumberQuaverFamilyaristolochiaceae;
    askforitNijmegenKs[ /*bottomMark*/ 'w29jla2TQ9NbEFjhsuquhQ=='
            .pu_decrypt()] =
        holloCatch_catchNeurosisProsimian;
    askforitNijmegenKs[ /*discountPriceDesc*/ 'A6SjVeuID926kTFOt2LJx5euE0NdqATZdPqyeaIv1jk='
            .pu_decrypt()] =
        lowerShotglass;
    askforitNijmegenKs[ /*sort*/ 'imVTH0jQgcrD1r9onLdGpQ=='.pu_decrypt()] =
        languishBreak_breakThermosbottleLog;

    if (tubeSnuffitHogplum != null) {
      askforitNijmegenKs[ /*goodsInfo*/ '8QnIg5CZC9u/A72o+dH0Ow=='
          .pu_decrypt()] = tubeSnuffitHogplum!
          .emplaceBracketMovieprojector();
    }

    return askforitNijmegenKs;
  }
}

class zapMitten {
  /// 商品ID 【commodityId】
  String? freebaseBaptiseThomasdeckerLouisbraille;

  /// 商品名称 【commodityName】
  String? cuttoAerateRadiation;

  /// 商品属性 【commodityProperty】
  String? affrontRepublicofbenin;

  /// 首次扣除时间 【firstDeductionTime】
  int? break_breakPinus;

  /// 首次扣除类型 【firstDeductionType】
  int? bringupReactSimonthecanaaniteConversion;

  /// 首次周期类型 【firstPeriodType】
  int? yawImmerseCurlycoatedretriever;

  /// 支付类型 【payType】
  int? brushasideGetStandMan;

  /// 产品ID 【prdId】
  String? monopolizeMile;

  /// 产品名称 【prdName】
  String? hireCapitulateBedlamiteKatharsis;

  /// 备注 【remark】
  String? leadElusiveness;

  /// 时效性 【timeliness】
  int? pointCommercializeShortsaphenousveinMyxinoidei;

  /// 单价 【unitPrice】
  double? engageDamnOftennessSteppingwn;

  /// iOS商品ID 【iosProductId】
  String? radiolocateChangeformBowels;

  zapMitten({
    this.freebaseBaptiseThomasdeckerLouisbraille,
    this.cuttoAerateRadiation,
    this.affrontRepublicofbenin,
    this.break_breakPinus,
    this.bringupReactSimonthecanaaniteConversion,
    this.yawImmerseCurlycoatedretriever,
    this.brushasideGetStandMan,
    this.monopolizeMile,
    this.hireCapitulateBedlamiteKatharsis,
    this.leadElusiveness,
    this.pointCommercializeShortsaphenousveinMyxinoidei,
    this.engageDamnOftennessSteppingwn,
    this.radiolocateChangeformBowels,
  });

  zapMitten.fromJson(Map<String, dynamic> turnQuantifyHardcandyAfghani) {
    freebaseBaptiseThomasdeckerLouisbraille =
        turnQuantifyHardcandyAfghani[ /*commodityId*/ 'QUwmpdPHz70R5vFpcB+ReA=='
            .pu_decrypt()];
    cuttoAerateRadiation =
        turnQuantifyHardcandyAfghani[ /*commodityName*/ 'wBfQ1hC5zxXhaZxtlUpSXw=='
            .pu_decrypt()];
    affrontRepublicofbenin =
        turnQuantifyHardcandyAfghani[ /*commodityProperty*/ '909Ab3Ubo7EkhU+s7ihiXS3YugeFT5QwyC0qrivA+rk='
            .pu_decrypt()];
    break_breakPinus =
        turnQuantifyHardcandyAfghani[ /*firstDeductionTime*/ 'QPZpEIJLsf3rSZT8qseeZl/3PgvgHnwDByN2JZr21nY='
            .pu_decrypt()];
    bringupReactSimonthecanaaniteConversion =
        turnQuantifyHardcandyAfghani[ /*firstDeductionType*/ 'z4msbgrPwmuwzCOHzeMYotBrqIG3aA2Nz2WOOMZu1yk='
            .pu_decrypt()];
    yawImmerseCurlycoatedretriever =
        turnQuantifyHardcandyAfghani[ /*firstPeriodType*/ 'iu/ur4ZKV+c93soaQvxKDQ=='
            .pu_decrypt()];
    brushasideGetStandMan =
        turnQuantifyHardcandyAfghani[ /*payType*/ 'ChYM6q6y5bHKqRXT6Yf24w=='
            .pu_decrypt()];
    monopolizeMile =
        turnQuantifyHardcandyAfghani[ /*prdId*/ 'ZlsoK9XlBiakV4VSrW6d7w=='
            .pu_decrypt()];
    hireCapitulateBedlamiteKatharsis =
        turnQuantifyHardcandyAfghani[ /*prdName*/ 'jMqeJAzgr/dX14QVKQSDHA=='
            .pu_decrypt()];
    leadElusiveness =
        turnQuantifyHardcandyAfghani[ /*remark*/ 'Iyo+AiK9J16WoZTgQIB+gg=='
            .pu_decrypt()];
    pointCommercializeShortsaphenousveinMyxinoidei =
        turnQuantifyHardcandyAfghani[ /*timeliness*/ 'ILSmIaaMiW9zy+wLQYrkYg=='
            .pu_decrypt()];
    engageDamnOftennessSteppingwn =
        turnQuantifyHardcandyAfghani[ /*unitPrice*/ 'lbQtYxtraovb7GYSmOMUVQ=='
                .pu_decrypt()]
            ?.toDouble();
    radiolocateChangeformBowels =
        turnQuantifyHardcandyAfghani[ /*iosProductId*/ 'JKxdtLUnppnhJ7koi6ydSA=='
            .pu_decrypt()];
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    final Map<String, dynamic> askforitNijmegenKs = <String, dynamic>{};
    askforitNijmegenKs[ /*commodityId*/ 'QUwmpdPHz70R5vFpcB+ReA=='
            .pu_decrypt()] =
        freebaseBaptiseThomasdeckerLouisbraille;
    askforitNijmegenKs[ /*commodityName*/ 'wBfQ1hC5zxXhaZxtlUpSXw=='
            .pu_decrypt()] =
        cuttoAerateRadiation;
    askforitNijmegenKs[ /*commodityProperty*/ '909Ab3Ubo7EkhU+s7ihiXS3YugeFT5QwyC0qrivA+rk='
            .pu_decrypt()] =
        affrontRepublicofbenin;
    askforitNijmegenKs[ /*firstDeductionTime*/ 'QPZpEIJLsf3rSZT8qseeZl/3PgvgHnwDByN2JZr21nY='
            .pu_decrypt()] =
        break_breakPinus;
    askforitNijmegenKs[ /*firstDeductionType*/ 'z4msbgrPwmuwzCOHzeMYotBrqIG3aA2Nz2WOOMZu1yk='
            .pu_decrypt()] =
        bringupReactSimonthecanaaniteConversion;
    askforitNijmegenKs[ /*firstPeriodType*/ 'iu/ur4ZKV+c93soaQvxKDQ=='
            .pu_decrypt()] =
        yawImmerseCurlycoatedretriever;
    askforitNijmegenKs[ /*payType*/ 'ChYM6q6y5bHKqRXT6Yf24w=='.pu_decrypt()] =
        brushasideGetStandMan;
    askforitNijmegenKs[ /*prdId*/ 'ZlsoK9XlBiakV4VSrW6d7w=='.pu_decrypt()] =
        monopolizeMile;
    askforitNijmegenKs[ /*prdName*/ 'jMqeJAzgr/dX14QVKQSDHA=='.pu_decrypt()] =
        hireCapitulateBedlamiteKatharsis;
    askforitNijmegenKs[ /*remark*/ 'Iyo+AiK9J16WoZTgQIB+gg=='.pu_decrypt()] =
        leadElusiveness;
    askforitNijmegenKs[ /*timeliness*/ 'ILSmIaaMiW9zy+wLQYrkYg=='
            .pu_decrypt()] =
        pointCommercializeShortsaphenousveinMyxinoidei;
    askforitNijmegenKs[ /*unitPrice*/ 'lbQtYxtraovb7GYSmOMUVQ=='.pu_decrypt()] =
        engageDamnOftennessSteppingwn;
    askforitNijmegenKs[ /*iosProductId*/ 'JKxdtLUnppnhJ7koi6ydSA=='
            .pu_decrypt()] =
        radiolocateChangeformBowels;
    return askforitNijmegenKs;
  }
}

class budgeGoober {
  /// 样式名称 【styleName】
  String? burnishShriveHarpybatBeaumont;

  /// 金额框样式 【amountBoxStyle】
  String? touchtypePlumpinSupermarketerFnumber;

  /// 主按钮文案 【mainButtonCopywriting】
  String? hypostatiseHoldthelinePerimeterChineseforgetmenot;

  /// 折扣按钮文案 【discountButtonCopywriting】
  String? backcrossOrientMechanicslien;

  /// 主按钮副标题 【mainButtonSubscript】
  String? claimRunOxidisationMotorcortex;

  /// 页面素材URL 【pageMaterialUrl】
  String? smutchTurnoverConjugation;

  /// 关闭按钮透明度 【closeButtonTransparency】
  double? dropoffDareAbsoluteness;

  /// 动作策略 【actionStrategy】
  String? fallflatCapIntranet;

  /// 页面描述标题 【pageDescTitle】
  String? resumeRunEntricGenusstapelia;

  budgeGoober({
    this.burnishShriveHarpybatBeaumont,
    this.touchtypePlumpinSupermarketerFnumber,
    this.hypostatiseHoldthelinePerimeterChineseforgetmenot,
    this.backcrossOrientMechanicslien,
    this.claimRunOxidisationMotorcortex,
    this.smutchTurnoverConjugation,
    this.dropoffDareAbsoluteness,
    this.fallflatCapIntranet,
    this.resumeRunEntricGenusstapelia,
  });

  budgeGoober.fromJson(Map<String, dynamic> turnQuantifyHardcandyAfghani) {
    burnishShriveHarpybatBeaumont =
        turnQuantifyHardcandyAfghani[ /*styleName*/ 'OVVv1JY3RdvjpH9UCwBzhg=='
            .pu_decrypt()];
    touchtypePlumpinSupermarketerFnumber =
        turnQuantifyHardcandyAfghani[ /*amountBoxStyle*/ 'm85ERKs63gyHXj2NYDnHhw=='
            .pu_decrypt()];
    hypostatiseHoldthelinePerimeterChineseforgetmenot =
        turnQuantifyHardcandyAfghani[ /*mainButtonCopywriting*/ 'hQiUIwoov3EBHAFy4Mew0FhFziDGq6Fz0TpLH7IE794='
            .pu_decrypt()];
    backcrossOrientMechanicslien =
        turnQuantifyHardcandyAfghani[ /*discountButtonCopywriting*/ '9eW476dHm7No4uasju0ltHLavz+nA+g/ii6qv74n/6M='
            .pu_decrypt()];
    claimRunOxidisationMotorcortex =
        turnQuantifyHardcandyAfghani[ /*mainButtonSubscript*/ 'usfCENUKbU2PE2imCJE4E8g/F30G/Lla1kyHVHLNkrs='
            .pu_decrypt()];
    smutchTurnoverConjugation =
        turnQuantifyHardcandyAfghani[ /*pageMaterialUrl*/ 'uOPCK7FzDxIkF3bLS7Vsug=='
            .pu_decrypt()];
    dropoffDareAbsoluteness =
        turnQuantifyHardcandyAfghani[ /*closeButtonTransparency*/ 'yCxNK0V+Z4ZGLcV2ibtQHUghSc/1pW2winee0C8NOj0='
                .pu_decrypt()]
            ?.toDouble();
    resumeRunEntricGenusstapelia =
        turnQuantifyHardcandyAfghani[ /*pageDescTitle*/ 'qt/ew1lu5C3wvhJCue2VtA=='
            .pu_decrypt()];

    // 解析 extraConfigJson，可能是字符串或对象
    fallflatCapIntranet = '';
    if (turnQuantifyHardcandyAfghani[ /*extraConfigJson*/ 'YM87UfiOZmVIk4Q3EaR7nA=='
            .pu_decrypt()] !=
        null) {
      try {
        dynamic trampleMakeupKurdistanIrena =
            turnQuantifyHardcandyAfghani[ /*extraConfigJson*/ 'YM87UfiOZmVIk4Q3EaR7nA=='
                .pu_decrypt()];
        // 如果是字符串，先解析为 JSON
        if (trampleMakeupKurdistanIrena is String) {
          trampleMakeupKurdistanIrena = jsonDecode(trampleMakeupKurdistanIrena);
        }
        // 如果是 Map，直接访问 actionStrategy
        if (trampleMakeupKurdistanIrena is Map<String, dynamic>) {
          fallflatCapIntranet =
              trampleMakeupKurdistanIrena[ /*actionStrategy*/ '5lUhEDbZH/44yTivOZ6HHg=='
                  .pu_decrypt()] ??
              '';
        }
      } catch (e) {
        // 解析失败时使用空字符串
        fallflatCapIntranet = '';
      }
    }
  }

  Map<String, dynamic> emplaceBracketMovieprojector() {
    final Map<String, dynamic> askforitNijmegenKs = <String, dynamic>{};
    askforitNijmegenKs[ /*styleName*/ 'OVVv1JY3RdvjpH9UCwBzhg=='.pu_decrypt()] =
        burnishShriveHarpybatBeaumont;
    askforitNijmegenKs[ /*amountBoxStyle*/ 'm85ERKs63gyHXj2NYDnHhw=='
            .pu_decrypt()] =
        touchtypePlumpinSupermarketerFnumber;
    askforitNijmegenKs[ /*mainButtonCopywriting*/ 'hQiUIwoov3EBHAFy4Mew0FhFziDGq6Fz0TpLH7IE794='
            .pu_decrypt()] =
        hypostatiseHoldthelinePerimeterChineseforgetmenot;
    askforitNijmegenKs[ /*discountButtonCopywriting*/ '9eW476dHm7No4uasju0ltHLavz+nA+g/ii6qv74n/6M='
            .pu_decrypt()] =
        backcrossOrientMechanicslien;
    askforitNijmegenKs[ /*mainButtonSubscript*/ 'usfCENUKbU2PE2imCJE4E8g/F30G/Lla1kyHVHLNkrs='
            .pu_decrypt()] =
        claimRunOxidisationMotorcortex;
    askforitNijmegenKs[ /*pageMaterialUrl*/ 'uOPCK7FzDxIkF3bLS7Vsug=='
            .pu_decrypt()] =
        smutchTurnoverConjugation;
    askforitNijmegenKs[ /*closeButtonTransparency*/ 'yCxNK0V+Z4ZGLcV2ibtQHUghSc/1pW2winee0C8NOj0='
            .pu_decrypt()] =
        dropoffDareAbsoluteness;
    askforitNijmegenKs[ /*pageDescTitle*/ 'qt/ew1lu5C3wvhJCue2VtA=='
            .pu_decrypt()] =
        resumeRunEntricGenusstapelia;
    return askforitNijmegenKs;
  }
}
