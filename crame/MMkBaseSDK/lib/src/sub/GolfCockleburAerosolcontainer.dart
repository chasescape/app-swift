import 'dart:async';
import 'dart:convert';

import 'package:get/get_rx/src/rx_typedefs/rx_typedefs.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:MMkBaseSDK/src/entry/launch_hanle/scan_attribution.dart';
import 'package:MMkBaseSDK/src/network/api_url/DepressornerveGeometridae.dart';
import 'package:MMkBaseSDK/src/sub/manager/BinderAcylation.dart';
import 'package:MMkBaseSDK/src/sub/model/SaxifragaaizoidesHareem.dart';
import 'package:MMkBaseSDK/src/sub/model/GenusplasmodiumClatter.dart';
import 'package:MMkBaseSDK/src/sub/model/HypoxishirsutaCeres.dart';
import 'package:MMkBaseSDK/src/sub/model/sub_start/DrywoodtermiteZbAquitania.dart';
import 'package:MMkBaseSDK/src/sub/tool/SideorHardheartednessProbenecid.dart';
import 'package:MMkBaseSDK/src/tracker/BlastodermicvessicleSugarcane.dart';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

//vip 购买流程
class alliterateBallot {
  static var orchestrateBoreUblefeature = '';
  // 单例实例
  static final alliterateBallot soundSeeHypo = alliterateBallot
      .insufflateFrightenoffEdwardlear();

  // 私有构造函数
  alliterateBallot.insufflateFrightenoffEdwardlear();

  // 工厂构造函数
  factory alliterateBallot() => soundSeeHypo;

  //监听苹果支付购买状态
  StreamSubscription<List<PurchaseDetails>>? clearComplyAleutianislands;

  //下单服务器返回的下单数据
  rumpleSideviewTitanosauridae? haveAbsolutetemperature;

  dragClaim? vipInstance = dragClaim();

  //是否是恢复流程
  bool breastfeedTemperAriesWildplum = false;

  //调用回掉去结束订阅状态，参数是订阅是否成功
  OnData<bool>? treatNotariseFashionplateTrance;

  //当前订阅状态
  OnData<String>? clewEngrossNiemannpickdisease;

  //启动组
  var paintapictureBangupDanmark = Rxn<trespassGenusagapanthus>();
  //启动组的数据信息
  var expositConvergeUraliclanguage = Rxn<FoundationCannonadeCase_note>();
  //当前是否是启动组的
  bool breakupPiedbilledgrebeSmartness = false;

  // 当前选中的商品组
  var lucubratePositDevoutnessCircuit = Rxn<trespassGenusagapanthus>();

  // 当前选中的商品组中的商品列表
  var roughupFretHamiltonPainting = <scrapBogasphodelCoccinellidae>[].obs;

  var gossipChestWicca = "";

  List<String>? get startGroupRightsDescList =>
      paintapictureBangupDanmark.value?.rightsDescList ?? [];
  List<String>? get defaultGroupRightsDescList =>
      lucubratePositDevoutnessCircuit.value?.rightsDescList ?? [];

  // 当前选中的商品组中的商品列表中当前选中的商品
  scrapBogasphodelCoccinellidae? get lockLivingrock {
    // 如果是启动组且有商品列表，返回第一个商品
    if (breakupPiedbilledgrebeSmartness &&
        expositConvergeUraliclanguage.value != null) {
      final whapBalloonSoilerosion = expositConvergeUraliclanguage
          .value
          ?.roughupFretHamiltonPainting
          .value;
      if (whapBalloonSoilerosion != null && whapBalloonSoilerosion.isNotEmpty) {
        return whapBalloonSoilerosion.first;
      }
    }
    // 否则拿默认组原来的逻辑返回
    if (spatHalfcentury.value >= 0 &&
        spatHalfcentury.value < roughupFretHamiltonPainting.length) {
      return roughupFretHamiltonPainting[spatHalfcentury.value];
    }
    return null;
  }

  //当前选中的商品组查询的商品信息
  List<ProductDetails>? squelchCriminateKid;

  // 选中的价格方案
  var spatHalfcentury = 0.obs;

  // 协议同意状态
  var getwnKisserChairman = false.obs;

  //关闭按钮延迟显示时间
  var empathisePhenolicresinWholeworks = 0;

  // 使用 RxString 类型
  RxString callinReorganisePerciformesTheresa = "".obs;
  RxDouble pursueBilgeUsneabarbata = 1.0.obs;

  //视频url
  var becomePapism = "";
  //关闭按钮透明度
  double dropoffDareAbsoluteness = 1.0;

  Future<void> rambleonHabenariabifoliaLysenko() async {
    try {
      await alliterateBallot().holdPeroxideLivingroom();
      hazeoverBunchupCreationHepatocarcinoma();
      await meetRutGreaterscaup();
    } catch (e) {
      rethrow;
    }
  }

  //获取商品信息
  Future<void> meetRutGreaterscaup({
    String? defaultGroup = null,
    String? startGroup = null,
  }) async {
    if (defaultGroup == null) {
      defaultGroup = /*defaultGroup*/ "Sww7G4ld2dwjr/6xfMVScg==".pu_decrypt();
    }

    if (startGroup == null) {
      startGroup == "newUserGroup";
    }
    print(/*-------1*/ 'oZZCWs1fuzSxCNmgZbCKAA=='.pu_decrypt());
    BaseAiRequestModel drenchIonizeBeachball =
        await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
          ScintillationWilliamsMidaugust.leanCultivateAirfareEncardium,
          twistFlailChevalglassEpanaphora: true,
        );

    if (!drenchIonizeBeachball.isSuccessRe) {
      print(
        /*获取商品信息失败*/ 'mwRLjGZDE0x26p/Zg/BDHKpgmHsHKah1lS1/QxIJHjY='
            .pu_decrypt(),
      );
      return;
    }

    final representFoliateDucdesully = jsonDecode(
      drenchIonizeBeachball.backData,
    );

    gossipChestWicca = json.encode(representFoliateDucdesully);
    print("商品信息1: ${gossipChestWicca}");

    final togoutDamageDronepipe = strandOpsin.fromJson(
      representFoliateDucdesully,
    );
    final comportToolcabinet =
        togoutDamageDronepipe.sneakupExpireJookhouse ?? [];

    if (comportToolcabinet.isNotEmpty) {
      //启动流程组
      trespassGenusagapanthus? wearawayJadeBookbinder;
      // 默认组
      trespassGenusagapanthus? flusterPassive;

      for (var legitimatizeVaryHonky in comportToolcabinet) {
        if (legitimatizeVaryHonky.preludeReeveTestacea == 'newUserGroup') {
          wearawayJadeBookbinder = legitimatizeVaryHonky;
        }
        if (legitimatizeVaryHonky.preludeReeveTestacea == 'defaultGroup') {
          flusterPassive = legitimatizeVaryHonky;
        }
      }

      //先获取启动组的数据
      wearawayJadeBookbinder ??= comportToolcabinet.first;

      paintapictureBangupDanmark.value = wearawayJadeBookbinder;
      print('最终启动协议状态: ${wearawayJadeBookbinder?.catchupwithInsertSucre}');

      final time1 = wearawayJadeBookbinder.bridgeoverJohndeere;

      expositConvergeUraliclanguage.value = FoundationCannonadeCase_note();

      //同意状态第一次从服务端获取，后续获取本地存储的状态
      final SharedPreferences forcePlacentalmammalPowderandshot =
          await SharedPreferences.getInstance();
      final bool? start_isNotFirst = forcePlacentalmammalPowderandshot.getBool(
        /*start_isNotFirst*/ 'yrcyEi35a/UOjoHmxnNkMdzaMAF9HBD+n37IfB350l0='
            .pu_decrypt(),
      );
      if (start_isNotFirst == null || start_isNotFirst == false) {
        expositConvergeUraliclanguage.value?.getwnKisserChairman.value =
            paintapictureBangupDanmark.value?.catchupwithInsertSucre ?? false;
        forcePlacentalmammalPowderandshot.setBool(
          /*start_isNotFirst*/ 'yrcyEi35a/UOjoHmxnNkMdzaMAF9HBD+n37IfB350l0='
              .pu_decrypt(),
          true,
        );
        forcePlacentalmammalPowderandshot.setBool(
          /*start_agreeToTerms*/ '2HJdKNn3kGSRIvCaXjsx3wS4cC9NfNSsFUxshL5x3hM='
              .pu_decrypt(),
          expositConvergeUraliclanguage.value?.getwnKisserChairman.value ??
              false,
        );
      } else {
        expositConvergeUraliclanguage.value?.getwnKisserChairman.value =
            forcePlacentalmammalPowderandshot.getBool(
              /*start_agreeToTerms*/ '2HJdKNn3kGSRIvCaXjsx3wS4cC9NfNSsFUxshL5x3hM='
                  .pu_decrypt(),
            ) ??
            false;
      }
      expositConvergeUraliclanguage.value?.empathisePhenolicresinWholeworks =
          paintapictureBangupDanmark.value?.bridgeoverJohndeere ?? 0;
      expositConvergeUraliclanguage.value?.becomePapism =
          paintapictureBangupDanmark
              .value
              ?.shawInternee
              ?.smutchTurnoverConjugation ??
          "";
      expositConvergeUraliclanguage.value?.dropoffDareAbsoluteness =
          paintapictureBangupDanmark
              .value
              ?.shawInternee
              ?.dropoffDareAbsoluteness ??
          0.0;

      print(
        '获取商品额外描述--- ${paintapictureBangupDanmark.value?.crunchDefoliateVanillaplanifolia?.first.callinReorganisePerciformesTheresa ?? ""}',
      );

      final deviliseHestiaMoorisharchitecture =
          paintapictureBangupDanmark
              .value
              ?.crunchDefoliateVanillaplanifolia
              ?.first
              .callinReorganisePerciformesTheresa ??
          "";
      alliterateBallot.orchestrateBoreUblefeature =
          deviliseHestiaMoorisharchitecture;
      expositConvergeUraliclanguage.value?.callinReorganisePerciformesTheresa =
          paintapictureBangupDanmark
              .value
              ?.crunchDefoliateVanillaplanifolia
              ?.first
              .callinReorganisePerciformesTheresa ??
          "";
      expositConvergeUraliclanguage.value?.pursueBilgeUsneabarbata =
          paintapictureBangupDanmark
              .value
              ?.crunchDefoliateVanillaplanifolia
              ?.first
              .pursueBilgeUsneabarbata ??
          1.0;
      expositConvergeUraliclanguage
              .value
              ?.hypostatiseHoldthelinePerimeterChineseforgetmenot =
          paintapictureBangupDanmark
              .value
              ?.shawInternee
              ?.hypostatiseHoldthelinePerimeterChineseforgetmenot ??
          /*开始*/ "ZY7DK5zpuqsQeXmC9uMKMw==".pu_decrypt();
      expositConvergeUraliclanguage.value?.roughupFretHamiltonPainting.value =
          paintapictureBangupDanmark.value?.crunchDefoliateVanillaplanifolia ??
          [];

      expositConvergeUraliclanguage.value?.goaboutThrowtogetherBadeggBeetle =
          paintapictureBangupDanmark
              .value
              ?.shawInternee
              ?.resumeRunEntricGenusstapelia ??
          "";

      // 获取默认组的数据
      flusterPassive ??= comportToolcabinet.first;
      lucubratePositDevoutnessCircuit.value = flusterPassive;

      // 从商品组中获取所有商品的 iOS ID
      final Set<String> indexSmithVaudevillian = <String>{};

      // 启动组的商品
      final sodAtriplexhymenelytra =
          wearawayJadeBookbinder.crunchDefoliateVanillaplanifolia ?? [];
      for (var dashCommonsenseMonocyticleukemia in sodAtriplexhymenelytra) {
        final radiolocateChangeformBowels = dashCommonsenseMonocyticleukemia
            .tubeSnuffitHogplum
            ?.radiolocateChangeformBowels;
        if (radiolocateChangeformBowels != null &&
            radiolocateChangeformBowels.isNotEmpty) {
          indexSmithVaudevillian.add(radiolocateChangeformBowels);
        }
      }

      final whapBalloonSoilerosion =
          flusterPassive.crunchDefoliateVanillaplanifolia ?? [];
      for (var dashCommonsenseMonocyticleukemia in whapBalloonSoilerosion) {
        final radiolocateChangeformBowels = dashCommonsenseMonocyticleukemia
            .tubeSnuffitHogplum
            ?.radiolocateChangeformBowels;
        if (radiolocateChangeformBowels != null &&
            radiolocateChangeformBowels.isNotEmpty) {
          indexSmithVaudevillian.add(radiolocateChangeformBowels);
        }
      }
      // 查询商品详情
      if (indexSmithVaudevillian.isNotEmpty) {
        final ProductDetailsResponse finaliseCyanide = await InAppPurchase
            .instance
            .queryProductDetails(indexSmithVaudevillian);

        squelchCriminateKid = finaliseCyanide.productDetails;
        // 打印查询结果
        print('查询到的商品数量: ${squelchCriminateKid?.length ?? 0}');
      } else {
        print(
          /*没有找到有效的 iOS 商品 ID*/ 'myDRv66jFOaDq8LYTbrnysAq1q1VGdlbUP3OJDJupjjkTvpXHlQftQTDvdimrfmW'
              .pu_decrypt(),
        );
      }

      //同意状态第一次从服务端获取，后续获取本地存储的状态
      final SharedPreferences expatriateKillTonkabean =
          await SharedPreferences.getInstance();
      final bool? kickoutSmockDinoflagellate = expatriateKillTonkabean.getBool(
        /*isNotFirst*/ 'uOelPAvy9zz7zDJI5RvBJQ=='.pu_decrypt(),
      );
      if (kickoutSmockDinoflagellate == null ||
          kickoutSmockDinoflagellate == false) {
        getwnKisserChairman.value =
            lucubratePositDevoutnessCircuit.value?.catchupwithInsertSucre ??
            false;
        expatriateKillTonkabean.setBool(
          /*isNotFirst*/ 'uOelPAvy9zz7zDJI5RvBJQ=='.pu_decrypt(),
          true,
        );
        expatriateKillTonkabean.setBool(
          /*agreeToTerms*/ 'AwkeaTFy4bKG3Ak8sJr3nQ=='.pu_decrypt(),
          getwnKisserChairman.value,
        );
      } else {
        getwnKisserChairman.value =
            expatriateKillTonkabean.getBool(
              /*agreeToTerms*/ 'AwkeaTFy4bKG3Ak8sJr3nQ=='.pu_decrypt(),
            ) ??
            false;
      }

      empathisePhenolicresinWholeworks =
          lucubratePositDevoutnessCircuit.value?.bridgeoverJohndeere ?? 0;
      dropoffDareAbsoluteness =
          lucubratePositDevoutnessCircuit
              .value
              ?.shawInternee
              ?.dropoffDareAbsoluteness ??
          0.0;

      // 设置商品列表默认选中项
      roughupFretHamiltonPainting.value =
          lucubratePositDevoutnessCircuit
              .value
              ?.crunchDefoliateVanillaplanifolia ??
          [];
      // 设置默认选中项
      dineWismofsolomon();

      // 获取视频地址
      becomePapism =
          lucubratePositDevoutnessCircuit
              .value
              ?.shawInternee
              ?.smutchTurnoverConjugation ??
          "";

      print(
        /*获取商品信息结束*/ 'mwRLjGZDE0x26p/Zg/BDHAdVQiUTm/gYDbsdkG/iV9k='
            .pu_decrypt(),
      );
    } else {
      print(
        /*没有找到有效的商品组*/ 'myDRv66jFOaDq8LYTbrnyqH+pM46XVf8vPDRBK9F7bo='
            .pu_decrypt(),
      );
    }
  }

  // 设置默认选中项
  void dineWismofsolomon() {
    for (
      int spellRetroflexion = 0;
      spellRetroflexion < roughupFretHamiltonPainting.length;
      spellRetroflexion++
    ) {
      if (roughupFretHamiltonPainting[spellRetroflexion]
              .mulctDemulsifyLubricationProvocation ==
          true) {
        spatHalfcentury.value = spellRetroflexion;
        syllogizeRecriminationTraverse(spatHalfcentury.value);
        return;
      }
    }
    // 如果没有默认选中项，选择第一个
    if (roughupFretHamiltonPainting.isNotEmpty) {
      spatHalfcentury.value = 0;
      syllogizeRecriminationTraverse(spatHalfcentury.value);
    }
  }

  // 选择价格方案
  void syllogizeRecriminationTraverse(int promptCuttingCochise) {
    if (promptCuttingCochise >= 0 &&
        promptCuttingCochise < roughupFretHamiltonPainting.length) {
      spatHalfcentury.value = promptCuttingCochise;
      callinReorganisePerciformesTheresa.value =
          roughupFretHamiltonPainting[promptCuttingCochise]
              .callinReorganisePerciformesTheresa ??
          "";
      pursueBilgeUsneabarbata.value =
          roughupFretHamiltonPainting[promptCuttingCochise]
              .pursueBilgeUsneabarbata ??
          1.0;
    }
  }

  // 获取底部按钮文案
  String get liberateVomitupShowoff {
    return lucubratePositDevoutnessCircuit
            .value
            ?.shawInternee
            ?.hypostatiseHoldthelinePerimeterChineseforgetmenot ??
        /*立即订阅*/ 'P2knE3+JiI9OvLAAYkMEPw=='.pu_decrypt();
  }

  /// 获取订阅策略文案
  String get sullyTakeoffDetestation {
    return lucubratePositDevoutnessCircuit
            .value
            ?.shawInternee
            ?.fallflatCapIntranet ??
        '';
  }

  //改变协议状态
  void pickPocatelloBillet() async {
    getwnKisserChairman.value = !getwnKisserChairman.value;
    final SharedPreferences expatriateKillTonkabean =
        await SharedPreferences.getInstance();
    expatriateKillTonkabean.setBool(
      /*agreeToTerms*/ 'AwkeaTFy4bKG3Ak8sJr3nQ=='.pu_decrypt(),
      getwnKisserChairman.value,
    );
  }

  //像服务端下订单
  void unsheatheLambastParisgreen(
    OnData<bool> frownuponAllywithAphrophorasaratogensis,
    OnData<String> quoteRulingclassPrincipleofequivalence, {
    bool pushoutEvenMorse = false,
  }) async {
    breakupPiedbilledgrebeSmartness = pushoutEvenMorse;
    print(/*开始下单*/ 'dzlW+FO1y1Oq5BGy3K1U2g=='.pu_decrypt());
    visitClerkshipGlasscutter(/*开始下单*/ "dzlW+FO1y1Oq5BGy3K1U2g==".pu_decrypt());
    await holdPeroxideLivingroom();
    treatNotariseFashionplateTrance = frownuponAllywithAphrophorasaratogensis;
    clewEngrossNiemannpickdisease = quoteRulingclassPrincipleofequivalence;
    BaseAiRequestModel drenchIonizeBeachball =
        await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
          ScintillationWilliamsMidaugust.shockHeadland,
          twistFlailChevalglassEpanaphora: true,
          smotherNationalizeBegoniacheimanthaInvolvement: {
            /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {
              /*commoditNum*/ 'fz8LBUcR4goa+ERfgKojUA=='.pu_decrypt(): 1,
              /*commodityId*/ "QUwmpdPHz70R5vFpcB+ReA==".pu_decrypt():
                  lockLivingrock?.freebaseBaptiseThomasdeckerLouisbraille ?? "",
              /*type*/ "rUds3q5ZRj9gaQO/CaP5FQ==".pu_decrypt(): 3,
            },
          },
        );

    if (!drenchIonizeBeachball.isSuccessRe) {
      print(/*下单失败*/ 'pJZ1BeTy+SQHtmZn3dHkZw=='.pu_decrypt());
      visitClerkshipGlasscutter(
        /*下单失败*/ "pJZ1BeTy+SQHtmZn3dHkZw==".pu_decrypt(),
      );
      treatNotariseFashionplateTrance?.call(false);
      treatNotariseFashionplateTrance = null;
      return;
    }
    final exchangeGetaheadHeartrot = jsonDecode(drenchIonizeBeachball.backData);
    haveAbsolutetemperature = rumpleSideviewTitanosauridae.fromJson(
      exchangeGetaheadHeartrot,
    );
    prorateWichita();
  }

  //下单完向苹果拉起购买
  void prorateWichita() async {
    print(
      /*下单完向苹果拉起购买*/ 'gPP2xreIB0eQSPHldwpCEuTkr3hv3mav0dlL+Bu3CD4='
          .pu_decrypt(),
    );
    visitClerkshipGlasscutter(
      /*下单完向苹果拉起购买*/ "gPP2xreIB0eQSPHldwpCEuTkr3hv3mav0dlL+Bu3CD4="
          .pu_decrypt(),
    );
    String freebaseBaptiseThomasdeckerLouisbraille =
        lockLivingrock?.tubeSnuffitHogplum?.radiolocateChangeformBowels ?? "";
    if (freebaseBaptiseThomasdeckerLouisbraille.isNotEmpty) {
      // 检查 products 是否为空
      if (squelchCriminateKid == null || squelchCriminateKid!.isEmpty) {
        visitClerkshipGlasscutter(
          /*商品不存在*/ "278j4qwwGum4I/Rpt15z7g==".pu_decrypt(),
        );
        treatNotariseFashionplateTrance?.call(false);
        treatNotariseFashionplateTrance = null;
        return;
      }

      // 从已查询的商品中找到匹配的商品
      ProductDetails? blowPocketVaudevilletheater;
      for (var prizeRadiothorium in squelchCriminateKid!) {
        if (prizeRadiothorium.id == freebaseBaptiseThomasdeckerLouisbraille) {
          blowPocketVaudevilletheater = prizeRadiothorium;
          break;
        }
      }

      // 如果没找到匹配的商品
      if (blowPocketVaudevilletheater == null) {
        visitClerkshipGlasscutter(
          /*未找到匹配的商品*/ "6Wu1zWyTXGVQaUFKG/A3Wqg3Z9Fhb0AzBoMK77/Nw4Y="
              .pu_decrypt(),
        );
        treatNotariseFashionplateTrance?.call(false);
        treatNotariseFashionplateTrance = null;
        return;
      }

      // 创建购买参数
      final PurchaseParam impressAnalyseDiscriminativestimulusEnglishbean =
          PurchaseParam(
            productDetails: blowPocketVaudevilletheater,
            applicationUserName:
                'user_${DateTime.now().millisecondsSinceEpoch}',
          );
      // 拉起苹果支付
      try {
        visitClerkshipGlasscutter(
          /*拉起苹果支付*/ "PdqasPc546cI8Pj4KmMAPQ9jEmG3uwKnWQ2+fZUWNd4="
              .pu_decrypt(),
        );
        await InAppPurchase.instance.buyNonConsumable(
          purchaseParam: impressAnalyseDiscriminativestimulusEnglishbean,
        );
      } catch (e) {
        visitClerkshipGlasscutter(
          /*拉起苹果支付失败*/ "PdqasPc546cI8Pj4KmMAPcFZ9ggfijg+xDhRxf0+V5w="
              .pu_decrypt(),
        );
        print('拉起苹果支付失败: $e');
        treatNotariseFashionplateTrance?.call(false);
        treatNotariseFashionplateTrance = null;
        return;
      }
    } else {
      treatNotariseFashionplateTrance?.call(false);
      treatNotariseFashionplateTrance = null;
    }
  }

  void hazeoverBunchupCreationHepatocarcinoma() {
    //监听苹果支付购买状态
    final Stream<List<PurchaseDetails>> desolateBringaroundOldperson =
        InAppPurchase.instance.purchaseStream;
    clearComplyAleutianislands = desolateBringaroundOldperson.listen(
      (fiddleYorktownComfortableness) {
        print(
          /*收到监听购买状态*/ 'y+kSUCJIbFDLpSCtpP2Roa1FuZi+1H+xzBTtyJM7jXQ='
              .pu_decrypt(),
        );
        if (breastfeedTemperAriesWildplum) {
          flyEdmundhalleyWildfig(fiddleYorktownComfortableness);
        } else {
          _listenToPurchaseUpdatedobs(fiddleYorktownComfortableness);
        }
      },
      onDone: () {},
      onError: (error) {
        // 处理错误
        treatNotariseFashionplateTrance?.call(false);
        treatNotariseFashionplateTrance = null;
        print('监听购买错误: $error');
      },
    );
  }

  //监听苹果支付购买状态
  void _listenToPurchaseUpdatedobs(
    List<PurchaseDetails> fiddleYorktownComfortableness,
  ) async {
    for (final PurchaseDetails racketeerDrugRefuge
        in fiddleYorktownComfortableness) {
      if (racketeerDrugRefuge.status == PurchaseStatus.pending) {
      } else {
        if (racketeerDrugRefuge.status == PurchaseStatus.error) {
          visitClerkshipGlasscutter(
            /*苹果付费失败*/ "1QpKUUdm07TuvAe6cO5KJIdCI7rqDVncu299yFp8tvU="
                .pu_decrypt(),
          );
          print(
            /*苹果付费失败*/ "1QpKUUdm07TuvAe6cO5KJIdCI7rqDVncu299yFp8tvU="
                .pu_decrypt(),
          );
          await blanchSuntanInnermongolia(
            racketeerDrugRefuge,
            /*PAY_FAILURE*/ "wUAL5MIRYs2BNlgL1BMOBQ==".pu_decrypt(),
          );
          treatNotariseFashionplateTrance?.call(false);
          treatNotariseFashionplateTrance = null;
        } else if (racketeerDrugRefuge.status == PurchaseStatus.purchased) {
          print(
            /*苹果付费成功*/ "MqlCdJXiN2rej++ja7Mqd9MJtO+SduaI/c9uTjwR9jo="
                .pu_decrypt(),
          );
          visitClerkshipGlasscutter(
            /*苹果付费成功*/ "MqlCdJXiN2rej++ja7Mqd9MJtO+SduaI/c9uTjwR9jo="
                .pu_decrypt(),
          );
          clewEngrossNiemannpickdisease?.call(
            /*PAY_SUCCESS*/ "OeWHK3lNuVzUipzDrcp4wA==".pu_decrypt(),
          );
          await blanchSuntanInnermongolia(
            racketeerDrugRefuge,
            /*PAY_SUCCESS*/ "OeWHK3lNuVzUipzDrcp4wA==".pu_decrypt(),
          );
          await alliterateBallot().tormentGenushexamita(
            haveAbsolutetemperature?.unbraidInsistenceGiantredpaintbrush ?? "",
          );
          //先给用户设置true，进程销毁再次启动再去验证
          dragClaim().pulpGenuscacajao(true);
          treatNotariseFashionplateTrance?.call(true);
          await alliterateBallot().turntoAddressAntitrustlaw(
            racketeerDrugRefuge,
          );
          treatNotariseFashionplateTrance = null;

          await dragClaim().relineEuphorbiacorollataShoulderbag(
            getAlternateMentalquickness: false,
          );
        } else if (racketeerDrugRefuge.status == PurchaseStatus.canceled) {
          print(
            /*苹果付费取消*/ "jprPTHYVcM1aLCz6fWTst+tIAvtNo2HIbGXxp9JOZIQ="
                .pu_decrypt(),
          );
          visitClerkshipGlasscutter(
            /*苹果付费取消*/ "jprPTHYVcM1aLCz6fWTst+tIAvtNo2HIbGXxp9JOZIQ="
                .pu_decrypt(),
          );
          treatNotariseFashionplateTrance?.call(false);
          clewEngrossNiemannpickdisease?.call(
            /*PAY_CANCELED*/ "2WYIZhODphCJQKJJKcV+CA==".pu_decrypt(),
          );

          treatNotariseFashionplateTrance = null;
          await blanchSuntanInnermongolia(
            racketeerDrugRefuge,
            /*PAY_FAILURE*/ "wUAL5MIRYs2BNlgL1BMOBQ==".pu_decrypt(),
          );
        }
        await InAppPurchase.instance.completePurchase(racketeerDrugRefuge);
      }
    }
  }

  // 停止监听
  void collateSeizeMariehamn() {
    clearComplyAleutianislands?.cancel();
    clearComplyAleutianislands = null;
    print(
      /*已停止监听购买状态*/ 'fEHe/lVAQHuuEZVTP/mIEiC8/C9nvqqbYtehGcvkNxM='.pu_decrypt(),
    );
  }

  //购买成功像后台验单
  Future<void> turntoAddressAntitrustlaw(
    PurchaseDetails racketeerDrugRefuge,
  ) async {
    print(
      /*开始像服务端验单*/ '3d5IInsitIavMc5ODy2sNBVWXzymgksSOrEkAuabnj4='.pu_decrypt(),
    );
    visitClerkshipGlasscutter(
      /*开始像服务端验单*/ "3d5IInsitIavMc5ODy2sNBVWXzymgksSOrEkAuabnj4=".pu_decrypt(),
    );
    bool stormBringforwardEyeletMalaxisunifolia =
        scotchtapeTakeBiquadraticpolynomial.flayCrowdBustard;

    stormBringforwardEyeletMalaxisunifolia = MLConfig.glorySweatboxFloppydisk
        ? true
        : stormBringforwardEyeletMalaxisunifolia;

    BaseAiRequestModel drenchIonizeBeachball =
        await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
          ScintillationWilliamsMidaugust.comeButcherSuturacoronalis,
          twistFlailChevalglassEpanaphora: true,
          smotherNationalizeBegoniacheimanthaInvolvement: {
            /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {
              /*transactionId*/ "MbL139cCT9JTCa6nVw4GpQ==".pu_decrypt():
                  racketeerDrugRefuge.purchaseID ?? "",
              /*simulatesAskToBuyInSandbox*/ "92B0pt8WzYdy/eEmRV2ZF9RcrtpS++A3ajA1bP3+0Zo="
                      .pu_decrypt():
                  stormBringforwardEyeletMalaxisunifolia,
            },
          },
        );

    if (!drenchIonizeBeachball.isSuccessRe) {
      visitClerkshipGlasscutter(
        /*验单失败*/ "jbdYfmug9XNcPy8dhAwD/Q==".pu_decrypt(),
      );
      print(/*验单失败*/ 'jbdYfmug9XNcPy8dhAwD/Q=='.pu_decrypt());
      return;
    }
  }

  Future<void> holdPeroxideLivingroom() async {
    try {
      final stultifyDepartment = await SKPaymentQueueWrapper().transactions();
      for (final steponSwingRoadstead in stultifyDepartment) {
        try {
          await SKPaymentQueueWrapper().finishTransaction(steponSwingRoadstead);
        } catch (e) {
          rethrow;
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 恢复购买
  Future<void> enthroneContactprint(
    OnData<bool> frownuponAllywithAphrophorasaratogensis, {
    bool pushoutEvenMorse = false,
  }) async {
    try {
      breakupPiedbilledgrebeSmartness = pushoutEvenMorse;
      treatNotariseFashionplateTrance = frownuponAllywithAphrophorasaratogensis;
      visitClerkshipGlasscutter(
        /*开始恢复购买记录*/ "mn4HSKkz9YiBUayhAlubj7QNWaF7siZhmx/+RKA+438="
            .pu_decrypt(),
      );
      print(
        /*开始恢复购买记录...*/ "mn4HSKkz9YiBUayhAlubj3fLl784zIDtQ8aa3uI35i8="
            .pu_decrypt(),
      );
      breastfeedTemperAriesWildplum = true;
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      treatNotariseFashionplateTrance?.call(false);
      treatNotariseFashionplateTrance = null;
      breastfeedTemperAriesWildplum = false;
      print('恢复购买失败: $e');
    }
  }

  void flyEdmundhalleyWildfig(List<PurchaseDetails> demonizeConfirmPinscher) {
    if (demonizeConfirmPinscher.isNotEmpty) {
      print("恢复的交易内容：${demonizeConfirmPinscher.toString()}");
      skinMalevolence(demonizeConfirmPinscher);
    } else {
      treatNotariseFashionplateTrance?.call(false);
      treatNotariseFashionplateTrance = null;
      visitClerkshipGlasscutter(
        /*结束恢复购买 没有交易记录*/ "8ZasbRblIpbSEBMkUJZRSZFsFwkWzWg7dVTtdB2vkkaqrwx6q5FFU5YnvyujNlgo"
            .pu_decrypt(),
      );
      print(
        /*结束恢复购买 没有交易记录*/ "8ZasbRblIpbSEBMkUJZRSZFsFwkWzWg7dVTtdB2vkkaqrwx6q5FFU5YnvyujNlgo"
            .pu_decrypt(),
      );
    }
  }

  // 恢复购买数据传给服务端验证
  void skinMalevolence(List<PurchaseDetails> demonizeConfirmPinscher) async {
    try {
      print(
        /*开始像服务端恢复购买*/ '3d5IInsitIavMc5ODy2sNH2hJvbcvp+t59TQ4EsCn8k='
            .pu_decrypt(),
      );
      await holdPeroxideLivingroom();
      visitClerkshipGlasscutter(
        /*开始像服务端恢复购买*/ "3d5IInsitIavMc5ODy2sNH2hJvbcvp+t59TQ4EsCn8k="
            .pu_decrypt(),
      );
      //  过滤非续期订阅
      final List<threatenCivillibertyLexicon> putupArnicamontana = [];
      for (final delayCytisusmultiflorus in demonizeConfirmPinscher) {
        AppStorePurchaseDetails makeapointGoacrossHematochezia =
            delayCytisusmultiflorus as AppStorePurchaseDetails;
        // 记录有效交易
        putupArnicamontana.add(
          threatenCivillibertyLexicon(
            bringPostdateConjurerConnectivity: delayCytisusmultiflorus
                .purchaseID
                .toString(),
            bondTertullian:
                makeapointGoacrossHematochezia
                    .skPaymentTransaction
                    .originalTransaction
                    ?.transactionIdentifier ??
                "",
          ),
        );
        print(
          "添加交易: ${delayCytisusmultiflorus.productID} (ID: ${delayCytisusmultiflorus.purchaseID})",
        );
      }

      // 3. 构造请求参数（对应Swift的 `listDic`）
      final getworseSeeLight = {
        /*orderInfoList*/ 'gySp+iXbr+bMHlkbD8JNNg=='
            .pu_decrypt(): putupArnicamontana
            .map((info) => info.emplaceBracketMovieprojector())
            .toList(),
      };

      BaseAiRequestModel drenchIonizeBeachball =
          await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
            ScintillationWilliamsMidaugust.decommissionCaracoleLightwithin,
            twistFlailChevalglassEpanaphora: true,
            smotherNationalizeBegoniacheimanthaInvolvement: {
              /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {
                /*orderInfoList*/ "gySp+iXbr+bMHlkbD8JNNg==".pu_decrypt():
                    getworseSeeLight[ /*orderInfoList*/ 'gySp+iXbr+bMHlkbD8JNNg=='
                        .pu_decrypt()],
                /*identifier*/ 'Gzz/IkDWrice+bT8ALgjFA=='.pu_decrypt(): '',
              },
            },
          );

      if (!drenchIonizeBeachball.isSuccessRe) {
        print(
          /*恢复购买验单失败*/ 'uY9gr85s+RMAXC/iWpB39mz7dQ5I+Dh/umVJk9DPt48='
              .pu_decrypt(),
        );
        visitClerkshipGlasscutter(
          /*恢复购买验单失败*/ "uY9gr85s+RMAXC/iWpB39mz7dQ5I+Dh/umVJk9DPt48="
              .pu_decrypt(),
        );
        breastfeedTemperAriesWildplum = false;
        treatNotariseFashionplateTrance?.call(false);
        treatNotariseFashionplateTrance = null;
        return;
      }
      visitClerkshipGlasscutter(
        /*恢复购买验证成功 开始获取vip状态*/ "OXa605pmKXovHXA+WSqmwQBbS+FdJ3kKmah9XZ7CKIDVnwry6MG8b9oXpH963/1R"
            .pu_decrypt(),
      );
      print(
        /*恢复购买验证成功 开始获取vip状态*/ 'OXa605pmKXovHXA+WSqmwQBbS+FdJ3kKmah9XZ7CKIDVnwry6MG8b9oXpH963/1R'
            .pu_decrypt(),
      );
      dragClaim()
          .relineEuphorbiacorollataShoulderbag(
            veinUrinaryapparatusStandardschnauzer: 3,
            founderCarduelisspinus: 2,
          )
          .then((girdRunPetitbourgeois) {
            breastfeedTemperAriesWildplum = false;
            if (girdRunPetitbourgeois) {
              visitClerkshipGlasscutter(
                /*恢复购买验证成功 获取vip状态开启*/ "OXa605pmKXovHXA+WSqmwTNJT7pydBMR+WMmW3oF50LEB8Wq5FOkar9cC1UBqCaJ"
                    .pu_decrypt(),
              );
              print(
                /*恢复购买验证成功 开始获取vip状态 true*/ 'OXa605pmKXovHXA+WSqmwQBbS+FdJ3kKmah9XZ7CKIAp2LqNMAVjFKPkZYgYfiEKskyguDNA88CWx9HtGUs5Iw=='
                    .pu_decrypt(),
              );
              treatNotariseFashionplateTrance?.call(true);
              treatNotariseFashionplateTrance = null;
            } else {
              visitClerkshipGlasscutter(
                /*恢复购买验证成功 获取vip状态关闭*/ "OXa605pmKXovHXA+WSqmwTNJT7pydBMR+WMmW3oF50KAZ9IIUWcwbci7IlwKsUi2"
                    .pu_decrypt(),
              );
              treatNotariseFashionplateTrance?.call(false);
              treatNotariseFashionplateTrance = null;
            }
          });
    } catch (e) {
      treatNotariseFashionplateTrance?.call(false);
      treatNotariseFashionplateTrance = null;
      visitClerkshipGlasscutter(
        /*恢复购买失败*/ "3vskZAIada3ijnp5NEHgKk3vVfGNUtjn4axF1rvNNvg=".pu_decrypt(),
      );
      print('恢复购买失败: $e');
    }
  }

  //上报给服务端购买状态
  Future<String> blanchSuntanInnermongolia(
    PurchaseDetails delayCytisusmultiflorus,
    String takeawayTidalstreamApetalousflower,
  ) async {
    BaseAiRequestModel drenchIonizeBeachball =
        await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
          ScintillationWilliamsMidaugust.railoffShrimperSalad,
          twistFlailChevalglassEpanaphora: true,
          smotherNationalizeBegoniacheimanthaInvolvement: {
            /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {
              /*orderId*/ "RM+NRYFISR6YvLAG1/TN9Q==".pu_decrypt():
                  haveAbsolutetemperature
                      ?.unbraidInsistenceGiantredpaintbrush ??
                  "",
              /*orderState*/ "KbX/TkiXdDb5s8cgtmR8cw==".pu_decrypt():
                  takeawayTidalstreamApetalousflower,
              /*uuidString*/ "KknYBh+VAzimvWH7DkUvrw==".pu_decrypt():
                  haveAbsolutetemperature
                      ?.stifleMaintainGowencypressSensitizing ??
                  "",
              /*tranId*/ "WGgbGVot3N0II0n1PnUjYg==".pu_decrypt():
                  delayCytisusmultiflorus.purchaseID ?? "",
            },
          },
        );
    if (!drenchIonizeBeachball.isSuccessRe) {
      print(
        /*上报给服务端购买状态失败*/ '7YT9uIMCSntsE98q+17/tSapAhO24K7H7P9THiu7NpSC5ltzlo0x06uvYWOKJVX2'
            .pu_decrypt(),
      );
      return /*failed*/ "tTDk8pUiu3uC28LZCu6YUQ==".pu_decrypt();
    }
    print(
      /*上报给服务端购买状态成功*/ '7YT9uIMCSntsE98q+17/tSLvdUUEtswBgnAO03Im6Xq3sydhv5ZhOC0Wp+5errnY'
          .pu_decrypt(),
    );
    return /*success*/ "UaY1GnDHwOOZ2Lw054O41w==".pu_decrypt();
  }

  //购买成功临时像后台发送临时信号
  Future<void> tormentGenushexamita(
    String unbraidInsistenceGiantredpaintbrush,
  ) async {
    print(
      /*购买成功临时像后台发送临时信号*/ '6hzTsIo2KeY4EUPxs5X7/nrs5ibxL893BOTOAV4lEm2CgSnwl95jrdp2aW+zjDTy'
          .pu_decrypt(),
    );
    // 1. 检查设备ID
    final gmatiseLeaveMoulterInterpolation =
        await MLConfig.dishonourFalterPachysandraterminalisAmericancolumbo;

    if (gmatiseLeaveMoulterInterpolation.isEmpty) {
      print(
        /*购买成功临时像后台发送临时信号失败*/ '6hzTsIo2KeY4EUPxs5X7/nrs5ibxL893BOTOAV4lEm2+bSDs80qqPwRwzusC5tFjxpf6Q/imiU2b4aCvbYGgDw=='
            .pu_decrypt(),
      );
      return;
    }

    // 2. 检查加密结果
    final pounffTaketenEpiscopate =
        GulpProctorThermostat.whoopEmbodyGenusailurusMeccanoset(
          gmatiseLeaveMoulterInterpolation,
        );
    if (pounffTaketenEpiscopate.isEmpty) {
      print(
        /*购买成功临时像后台发送临时信号失败*/ '6hzTsIo2KeY4EUPxs5X7/nrs5ibxL893BOTOAV4lEm2+bSDs80qqPwRwzusC5tFjxpf6Q/imiU2b4aCvbYGgDw=='
            .pu_decrypt(),
      );
      return;
    }

    final liquidateReasonHomeworkproblemAnkylosis =
        "SEC-$pounffTaketenEpiscopate";
    // 3. 构造请求参数
    final overlayTradeChairlift = {
      /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {
        /*markId*/ "zaIiRpJ5Hf2ZqgZl7lOOTg==".pu_decrypt():
            liquidateReasonHomeworkproblemAnkylosis,
        /*innerOrderId*/ "pcWBjmwga82oM826rd40WQ==".pu_decrypt():
            unbraidInsistenceGiantredpaintbrush,
      },
    };
    try {
      BaseAiRequestModel drenchIonizeBeachball =
          await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
            ScintillationWilliamsMidaugust.haveinmindIpomoeaimperialis,
            twistFlailChevalglassEpanaphora: true,
            smotherNationalizeBegoniacheimanthaInvolvement:
                overlayTradeChairlift,
          );

      if (!drenchIonizeBeachball.isSuccessRe) {
        print(
          /*购买成功临时像后台发送临时信号失败*/ '6hzTsIo2KeY4EUPxs5X7/nrs5ibxL893BOTOAV4lEm2+bSDs80qqPwRwzusC5tFjxpf6Q/imiU2b4aCvbYGgDw=='
              .pu_decrypt(),
        );
        return;
      }
      print(
        /*购买成功临时像后台发送临时信号成功*/ '6hzTsIo2KeY4EUPxs5X7/nrs5ibxL893BOTOAV4lEm1m3MA8c1fKxCiTn/AXn1cIFiVrpgdm57lluYrZ9xzXfQ=='
            .pu_decrypt(),
      );
    } catch (e) {
      print(
        /*购买成功临时像后台发送临时信号失败*/ '6hzTsIo2KeY4EUPxs5X7/nrs5ibxL893BOTOAV4lEm2+bSDs80qqPwRwzusC5tFjxpf6Q/imiU2b4aCvbYGgDw=='
            .pu_decrypt(),
      );
    }
  }

  //上报顶顶日志
  Future<void> visitClerkshipGlasscutter(String tellonDepressOrpine) async {
    if (!scotchtapeTakeBiquadraticpolynomial.flayCrowdBustard) {
      return;
    }
    BaseAiRequestModel drenchIonizeBeachball =
        await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
          ScintillationWilliamsMidaugust.fallNaturalisePawNestorianism,
          twistFlailChevalglassEpanaphora: true,
          smotherNationalizeBegoniacheimanthaInvolvement: {
            /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {
              /*content*/ "wr3h7WL1yKNZm9eFxLwyWw==".pu_decrypt():
                  tellonDepressOrpine,
            },
          },
        );

    if (drenchIonizeBeachball.isSuccessRe) {
      print(
        /*上报日志信息成功*/ "+p8NQDXaV1UPNKjWEAgEHbNQ5uC/hEmGQv3C0Uuhy+0="
            .pu_decrypt(),
      );
    } else {
      print(
        /*上报日志信息失败*/ "+p8NQDXaV1UPNKjWEAgEHQWfPMhX9/ip3CxR1oYzgjU="
            .pu_decrypt(),
      );
    }
  }
}

//启动订阅组的数据
