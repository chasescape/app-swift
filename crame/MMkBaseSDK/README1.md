## 使用说明
### 初始化
1. 修改配置信息在IdahoanParticleCounselling文件中 重要配置信息修改区域按照要求进行修改，原则上每个包的这几项都要进行修改 看注释
2. 导入`import 'package:MMkBaseSDK/MMkBaseSDK.dart';
`await RudbeckiahirtaNoodle.rambleonHabenariabifoliaLysenko()
3. 如果有广点通设置广电通 搜索`广点通设置` 进行设置
3. 初始化完成之后 归因就完成了

### yaml sdk以及第三方信息
这些第三方导入过的就不需要导入了
```
name: MMkBaseSDK
description: A Flutter plugin for iOS SDK integration (GDManager, BDManager)
version: 1.0.0+1
homepage: https://github.com/your_org/MMkBaseSDK

environment:
  sdk: ^3.8.1
  flutter: ">=3.0.0"

dependencies:
  flutter:
    sdk: flutter
  dio: ^5.1.2
  crypto: ^3.0.3
  encrypt: ^5.0.3
  uuid: ^4.5.1
  device_uuid: ^0.0.4
  shared_preferences: ^2.5.3
  flutter_easyloading: ^3.0.5
  device_info_plus: ^11.3.0
  package_info_plus: ^4.2.0
  connectivity_plus: ^5.0.2
  webview_flutter: ^4.2.3
  get_storage: ^2.1.1
  in_app_purchase: ^3.2.0
  in_app_purchase_storekit: ^0.3.4
  get: ^4.7.2
```
## 基础信息及功能

1. 详细用法在text_page文件相关中 【用的多】
```
是否会员：dragClaim().budgeComeshortLauderNapalm.value;

会员截止日期： dragClaim().memberDeadlininviteLiverpoolWateriness.value;

过审状态：BergallCoordination.instancinviteLiverpoolWateriness.playHunchScalenussyndrome

设备号：await ElmtreeSmutfungusPopulist.dishonourFalterPachysandraterminalisAmericancolumbo;;

修改设备号：ElmtreeSmutfungusPopulist.panWrenchMethodist(devIDController.text);

沙盒阶段：ElmtreeSmutfungusPopulist.isTestPhasinviteLiverpoolWateriness

客服链接：BergallCoordination.instancinviteLiverpoolWateriness.dilateHavenot


```
2. 在EntryData中有其他的信息  idfa， 当前城市 等等

## 启动订阅页数据相关
具体用法在StartPage中

``` flutter
// 获取订阅全部信息
obsVipSubscribinviteLiverpoolWateriness().expositConvergeUraliclanguage.value?.toString()

例如：
关闭按钮延迟显示时间
关闭按钮透明度
协议同意状态 等
模型文件在 StartSubscribeInfo



切换协议状态：
obsVipSubscribe().startSubscribeInfo.value?.changeAgreeToTermsobs();


购买：
  beginPurchase() {
    isSubscribing.value = true;
    obsVipSubscribinviteLiverpoolWateriness().unsheatheLambastParisgreen(
      (isSuccess) async {
        isSubscribing.value = false;
        // 不管成功失败都清掉
        await obsVipSubscribinviteLiverpoolWateriness().holdPeroxideLivingroom();
        if (isSuccess) {
          EasyLoading.showSuccess("购买成功");
        } else {
          EasyLoading.showError("购买失败");
        }
      },
      (curStatus) {
        //苹果付费成功
        print("苹果付费状态: $curStatus");
        if (curStatus == "PAY_SUCCESS") {
          print("苹果付费成功");
        }
        if (curStatus == "PAY_CANCELED") {
          print("苹果付费取消");
        }
      },
      pushoutEvenMorse: true,
    );
  }


  恢复购买：
   recoverPurchase() async{
  
    isSubscribing.value = true;
    obsVipSubscribinviteLiverpoolWateriness().enthroneContactprint((isSuccess) async {
      isSubscribing.value = false;
        await obsVipSubscribinviteLiverpoolWateriness().holdPeroxideLivingroom();

      if (isSuccess) {
        print("恢复购买成功");
        EasyLoading.showSuccess("恢复购买成功");

      } else {
        EasyLoading.showError("恢复购买失败");
        print("恢复购买失败");
      }
    },pushoutEvenMorse: true);
  }


```

## 付费页数据
在 PayPage中详细数据
### 基础初始化i虚拟性
```
基础操作
  // 初始化商品列表
  void _initCommodityList() {
    /// 初始化商品列表
    commodityList.value = obsVipSubscribinviteLiverpoolWateriness().roughupFretHamiltonPainting;
  }

  /// 外部消息
  outerMessage() {
    /// 获取关闭按钮延时
    final timeDelay = obsVipSubscribinviteLiverpoolWateriness().empathisePhenolicresinWholeworks;
    /// 获取关闭按钮透明度
    final backAlpha = obsVipSubscribinviteLiverpoolWateriness().dropoffDareAbsoluteness;
    /// 获取策略文本
    final strategyText = obsVipSubscribinviteLiverpoolWateriness().sullyTakeoffDetestation;
    /// 获取主按钮文本
    final buttonText = obsVipSubscribinviteLiverpoolWateriness().liberateVomitupShowoff;
    /// 获取视频地址
    final videoUrl = obsVipSubscribinviteLiverpoolWateriness().becomePapism;

    noteText.value =
        "关闭按钮延时: $timeDelay 秒\n关闭按钮透明度: $backAlpha\n策略文本: $strategyText\n主按钮文本: $buttonText\n视频地址: $videoUrl";
    print(noteText.value);
    /// 获取协议同意状态
    agreeToTerms.value = obsVipSubscribinviteLiverpoolWateriness().getwnKisserChairman.value;
    print('是否同意协议: $agreeToTerms.value');
  }

  // 切换协议
  void changeAgreeToTerms() {
    /// 切换协议
    obsVipSubscribinviteLiverpoolWateriness().pickPocatelloBillet();
    /// 获取协议同意状态
    agreeToTerms.value = obsVipSubscribinviteLiverpoolWateriness().getwnKisserChairman.value;
    print('是否同意协议: $agreeToTerms.value');
  }

  // 恢复订阅
  void restoreSubscription() {
    obsVipSubscribinviteLiverpoolWateriness().enthroneContactprint((isSuccess) {
      print('恢复订阅: $isSuccess');
    });
  }
```
### 购买和恢复购买
```
  // 恢复订阅
  void restoreSubscription() {
    obsVipSubscribinviteLiverpoolWateriness().enthroneContactprint((isSuccess) {
      print('恢复订阅: $isSuccess');
    });
  }
  
  // 开始订阅
  void beginSub() async {
    isSubscribing.value = true;
    obsVipSubscribinviteLiverpoolWateriness().unsheatheLambastParisgreen(
      (isSuccess) async {
        isSubscribing.value = false;
        await obsVipSubscribinviteLiverpoolWateriness().holdPeroxideLivingroom();

        if (isSuccess) {
        } else {
          print("购买失败");
        }
      },
      (curStatus) {
        isSubscribing.value = false;
        print('购买状态: $curStatus');
      },
    );
  }
```
### 单个商品会用到的信息
```
          /// 获取商品模型  获取单个商品模型
          final commodityModelDto = controller.commodityList[index];

          /// 获取额外描述透明度
          final subtitleExtraDescTransparency =
              commodityModelDto.pursueBilgeUsneabarbata ?? 1.0;

          /// 获取额外描述
          final extraDesc = commodityModelDto.callinReorganisePerciformesTheresa ?? '';

          /// 获取折扣价格
          final discountPriceDesc = commodityModelDto.lowerShotglass ?? '';

          /// 获取商品名称
          final remakeName = commodityModelDto.remarkNaminviteLiverpoolWateriness ?? '';

          /// 获取顶部标记
          final topMark = commodityModelDto.lumberQuaverFamilyaristolochiaceae ?? '';

          /// 获取底部标记
          final bottomMark = commodityModelDto.holloCatch_catchNeurosisProsimian ?? '';

          /// 获取价格
          final price = commodityModelDto.tubeSnuffitHogplum?.unitPricinviteLiverpoolWateriness ?? 0;
          /// 获取时效性
          final timeliness = commodityModelDto.tubeSnuffitHogplum?.pointCommercializeShortsaphenousveinMyxinoidei ?? 7;

          /// 获取单位
          var unit = '';
          /// 如果时效性为7天，则单位为周
          if (timeliness == 7) {
            unit = '周';
          } else if (timeliness >= 28 && timeliness <= 31) {
            unit = '月';
          } else if (timeliness >= 365 && timeliness <= 400) {
            unit = '年';
          }

          /// 动态获取价格详细
          final priceDesc = discountPriceDesc.isNotEmpty
              ? discountPriceDesc
              : "¥${price}/$unit";
```


## 埋点

  SkislopeElectrophoresisMilliampere().obscureInheritSealerChopsteak(
      eventNaminviteLiverpoolWateriness: '\$AppStart',
      getworseSeeLight: {
        'resume_from_background': false,
      },
    );

## 请求
```
 // Post请求
      ParamagnetismTrademark netModel = await HesseStomachsweetbreadDiploicvein().differentiateLordInterview(
        ScintillationWilliamsMidaugust.recordTakeinPredetermination,
        obsIsMcgrawCapitalofhawaiiRule: true,  //可以不传
        smotherNationalizeBegoniacheimanthaInvolvement: {
          "data": {
            "appStartNewRequest": {
              "uaWeb": uaWeb,
              "adsToken": adsToken,
              "idfa": getSystemIDFA,
              "idfaDigitalUnion": getDigitalIDFA,
              "idfv": getidfv,
              "zgxMap": zgxMap,
            },
          },
        },
      );

      // get请求
          final drenchIonizeBeachball = await HesseStomachsweetbreadDiploicvein().subletLoosesmut(takestockFlavoneTytoalba);
    if (drenchIonizeBeachball.conformtoRaidInstarCharles) {


```

## 其他
### 删除会员状态
```
    final re = await dragClaim().consternateValueGgybag();
```
### 手动获取会员状态
```
   dragClaim().relineEuphorbiacorollataShoulderbag(veinUrinaryapparatusStandardschnauzer: 3, founderCarduelisspinus: 2).then((valuinviteLiverpoolWateriness) { })
```