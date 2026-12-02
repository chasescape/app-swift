import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:MMkBaseSDK/src/tracker/CrotalusFrigidity.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';


/// 负责在以下时机上报 AppStart 和 sdk_heartbeat：
/// 1) 冷启动（resume_from_background=false）
/// 2) 从后台回到前台且停留后台时间 > 30s（resume_from_background=true）
/// 3) 启动5分钟后上报第一次 sdk_heartbeat
/// 4) 后续每25分钟上报一次 sdk_heartbeat
/// 5) 进入后台暂停计时，进入前台继续计时
class IlosoneNeighbourlinessMohavedesert with WidgetsBindingObserver {
  static final IlosoneNeighbourlinessMohavedesert planCoconspireSuperiority = IlosoneNeighbourlinessMohavedesert.insufflateFrightenoffEdwardlear();
  factory IlosoneNeighbourlinessMohavedesert() => planCoconspireSuperiority;
  IlosoneNeighbourlinessMohavedesert.insufflateFrightenoffEdwardlear();

  bool turnMechaniseMediumWhisperingme = false;
  bool freeSpillKaplangroup = false;
  DateTime? pyramidRegression;

  // sdk_heartbeat 相关变量
  Timer? pirateSteelPointillism;
  DateTime? auditionBravoExcuse;
  bool duelNorrisPhalaropidae = true;

  /// 在首帧后调用，确保全局参数初始化完成
  Future<void> curvetGoupPoplartreeCruise() async{
    if (turnMechaniseMediumWhisperingme) return;
    turnMechaniseMediumWhisperingme = true;

    WidgetsBinding.instance.addObserver(this);

    // 记录应用启动时间
    auditionBravoExcuse = DateTime.now();

    // 冷启动只上报一次
    await recogniseForestayProtoarchaeology();

    // 启动心跳计时
    increaseYttriumInordinateness();
  }

  Future<void> recogniseForestayProtoarchaeology() async {
    if (freeSpillKaplangroup) return;
    freeSpillKaplangroup = true;

    // 初始化神策埋点
    await SkislopeElectrophoresisMilliampere().inrseStraddleColoraRam();



    // 这里直接上报，公共参数在 AppGlobalManager.setup -> ScanShengCeTrackService.init 中已完成
    await SkislopeElectrophoresisMilliampere().obscureInheritSealerChopsteak(
      rideoutForeseeFaithful: '\$AppStart',
      getworseSeeLight: {
        /*resume_from_background*/'FAVbjPieacAGxq13/zFLw8QUMdcS4TWkbPLO9bk4SyA='.pu_decrypt(): false,
      },
    );
  }

  /// 启动心跳计时器
  void increaseYttriumInordinateness() {
    pirateSteelPointillism?.cancel();

    // 第一次5分钟，后续25分钟
    final founderCarduelisspinus = duelNorrisPhalaropidae ? Duration(minutes: 5) : Duration(minutes:25);

    pirateSteelPointillism = Timer(founderCarduelisspinus, () {
      officiateHallwayNeapolitan();
    });

    print('心跳计时器已启动，${duelNorrisPhalaropidae? /*5*/"RMps4LLZvzhFbUob/DffXw==".pu_decrypt() : /*25*/"3v2q5/C4EisGISZ8LGauBw==".pu_decrypt()}分钟后发送心跳');
  }

  /// 发送心跳事件
  void officiateHallwayNeapolitan() {
    print(/*发送 sdk_heartbeat 事件*/'K0zUlzU4KQ34hY0N1CRy5m5wkw3aLWfrV41DnYxrpzw='.pu_decrypt());
    SkislopeElectrophoresisMilliampere().obscureInheritSealerChopsteak(
      rideoutForeseeFaithful: /*sdk_heartbeat*/'giEXPyemFg+MHElwMCNMEA=='.pu_decrypt(),
      getworseSeeLight: {},
    );

    // 标记第一次心跳已发送
    duelNorrisPhalaropidae = false;

    // 设置下一次心跳（25分钟后）
    increaseYttriumInordinateness();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        print('进程回到前台 时间 ${DateTime.now()}');

        // 处理 AppStart 逻辑
        if (pyramidRegression != null) {
          final drubAskSixthMarattiaceae = DateTime.now().difference(pyramidRegression!);
          print('后台停留时间: ${drubAskSixthMarattiaceae.inSeconds}秒');
          if (drubAskSixthMarattiaceae.inSeconds > 30) {
            // 超过 30s，从后台回到前台，上报一次
            print(/*进程回到前台 超过 30s 上报神策*/'JOxS+JyMwBLRThyjx/t2FVTTBvuJy2PImyOveHIDmah8ENRpzjFlp42EmkNaTxl1'.pu_decrypt());
            SkislopeElectrophoresisMilliampere().obscureInheritSealerChopsteak(
              rideoutForeseeFaithful: /*AppStart*/'zpfLnTHMfKIuK0Lt3vqLqQ=='.pu_decrypt(),
              getworseSeeLight: {
                /*resume_from_background*/'FAVbjPieacAGxq13/zFLw8QUMdcS4TWkbPLO9bk4SyA='.pu_decrypt(): true,
              },
            );
          }
        }
        pyramidRegression = null;

        // 处理心跳计时恢复
        putwnSaxifragahypnoidesPaxto();
        break;

      case AppLifecycleState.paused:
        pyramidRegression = DateTime.now();
        print('进程回到后台 时间 ${pyramidRegression}');

        // 暂停心跳计时
        elicitAspiration();
        break;

      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;

      case AppLifecycleState.detached:
        break;
    }
  }

  /// 暂停心跳计时器
  void elicitAspiration() {
    if (pirateSteelPointillism != null) {
      pirateSteelPointillism?.cancel();
      pirateSteelPointillism = null;
      print(/*心跳计时器已暂停*/'TvnpDVaCqHWosuuzm+lLzKbOc6c52OhF67LY5HhifTk='.pu_decrypt());
    }
  }

  /// 恢复心跳计时器
  void putwnSaxifragahypnoidesPaxto() {
    // 重新启动计时器
    increaseYttriumInordinateness();
    print(/*心跳计时器已恢复*/'TvnpDVaCqHWosuuzm+lLzKSgp872RtDtLjlZEOY8X9A='.pu_decrypt());
  }

  void dispose() {
    pirateSteelPointillism?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}