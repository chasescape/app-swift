import 'dart:async';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/mine/tool/web_tool.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/tool/dialog_tool.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/pages/sub/model/ai_feature_item_model.dart';
import 'package:ttfluttersdk/util/store1/pre_tool.dart';

class AiSubPageController extends GetxController {
  final videoUrlStr = "".obs;

  var isSubscribing = false.obs;

  // 功能列表数据
  final featureList = <AiFeatureItemModel>[
    AiFeatureItemModel(text: '1000+模版每周上新'),
    AiFeatureItemModel(text: '会员专属快速制作通道'),
    AiFeatureItemModel(text: '高清晰作品无限制保存'),
    AiFeatureItemModel(text: '新用户限时免费体验'),
    AiFeatureItemModel(text: '活动结束后48/周'),
  ].obs;

  // 倒计时相关
  final countdownText = '23:59:30'.obs;
  Timer? _countdownTimer;
  int _countdownEndTime = 0; // 倒计时结束时间戳（毫秒）

  AiSubPageController();

  /// 数据
  final data =
      alliterateBallot().expositConvergeUraliclanguage.value ??
      FoundationCannonadeCase_note();

  /// 是否显示关闭按钮
  var isShowCloseButton = false.obs;

  var isCloseAlpha = 1.0.obs;

  /// 是否旋转协议
  var isCheckSelected = false.obs;

  /// 视频url字符串
  var videoUrlString = "".obs;

  /// 额外描述字符串
  var extraDescriptionString = "".obs;

  /// 额外描述透明度
  var extraDescriptionTransparency = 1.0.obs;

  /// 主按钮文案字符串
  var buttonTextString = "".obs;

  var originFromPosition = "";

  var templateId = "";
  var productId = "";
  var topID = "";

  var productName = "";

  var isFromAuto = false;

  @override
  void onInit() {
    super.onInit();
    print("AiSubPageController onInit");

    if (Get.arguments is SubTransModel) {
      final subTransModel = Get.arguments as SubTransModel;
      originFromPosition = subTransModel.fromPostion;
      templateId = subTransModel.templateId;
      productId = subTransModel.productId;
      topID = subTransModel.topID;
      isFromAuto = subTransModel.isFromAuto;
      print("originFromPosition: $originFromPosition");
    }
    _initCountdown();

    onInitData();
  }

  /// 数据
  onInitData() async {
    print("AiSubPageController onInitData");

    print(data.toString());
    {
      final delayTime = data.empathisePhenolicresinWholeworks;

      print('订阅页延迟时间: $delayTime');
      print(data.toString());
      Future.delayed(Duration(seconds: delayTime)).then((value) {
        isShowCloseButton.value = true;
      });
      isCloseAlpha.value = data.dropoffDareAbsoluteness;
      isCheckSelected.value = data.getwnKisserChairman.value;

      final rightsDescList = alliterateBallot().startGroupRightsDescList ?? [];


      // 文本行解析：'-' 开头显示标题图标；'*' 代表有打勾符号
      featureList.value = rightsDescList.map((line) {
        String text = line.trim();

        bool isTitle = line.startsWith('-');
        bool isHasXing = line.startsWith('*');

        if (isTitle || isHasXing) {
          text = line.substring(1).trim();
        }

        return AiFeatureItemModel(
            text: text, isTitle: isTitle, isHasXing: isHasXing);
      }).toList();

      //额外描述添加
      featureList.add(
        AiFeatureItemModel(
            text: data.callinReorganisePerciformesTheresa, isExtra: true),
      );

      videoUrlString.value = data.becomePapism;
      videoUrlStr.value = data.becomePapism;
      extraDescriptionString.value = data.callinReorganisePerciformesTheresa;

      extraDescriptionTransparency.value = data.pursueBilgeUsneabarbata;
      buttonTextString.value =
          data.hypostatiseHoldthelinePerimeterChineseforgetmenot;

      final productName = data.productName;
      this.productName = productName;
    }
    print(
      'productName: $productName, templateId: $templateId, originFromPosition: $originFromPosition',
    );
    TraceProcess.subAciton(1, productName, templateId, originFromPosition, productId, topID);
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    super.onClose();
  }

  /// 初始化倒计时
  Future<void> _initCountdown() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final savedEndTime = await PreTool.getSubscriptionCountdownEndTime();

    if (savedEndTime == null || savedEndTime <= now) {
      // 没有保存的结束时间或已过期，重新开始24小时倒计时
      _countdownEndTime = now + (24 * 3600 * 1000); // 24小时后
      await PreTool.setSubscriptionCountdownEndTime(_countdownEndTime);
    } else {
      // 使用保存的结束时间
      _countdownEndTime = savedEndTime;
    }

    _startCountdown();
  }

  /// 开始倒计时
  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final remaining = _countdownEndTime - now;

      if (remaining > 0) {
        _updateCountdownText(remaining);
      } else {
        // 倒计时结束，重新开始24小时倒计时
        _restartCountdown();
      }
    });
  }

  /// 重新开始24小时倒计时
  Future<void> _restartCountdown() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    _countdownEndTime = now + (24 * 3600 * 1000); // 24小时后
    await PreTool.setSubscriptionCountdownEndTime(_countdownEndTime);
    _updateCountdownText(24 * 3600 * 1000);
  }

  /// 更新倒计时文本
  void _updateCountdownText(int remainingMilliseconds) {
    final remainingSeconds = remainingMilliseconds ~/ 1000;
    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    final seconds = remainingSeconds % 60;
    countdownText.value =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void onContinueTap() async {
    // 判断是否勾选协议
    if (!isCheckSelected.value) {
      bool result = await DialogTool.showCheckDialog();
      if (result) {
        isCheckSelected.value = true;
        TraceProcess.subAciton(2, productName, templateId, originFromPosition, productId, topID);
        onContinueTap();
      }
      return;
    }

    TraceProcess.subAciton(3, productName, templateId, originFromPosition, productId, topID);

    // TODO: 处理继续按钮点击逻辑
    print('继续按钮被点击');
    isSubscribing.value = true;
    EasyLoading.show();

    TraceProcess.subAciton(4, productName, templateId, originFromPosition, productId, topID);

    alliterateBallot().unsheatheLambastParisgreen(
      (isSuccess) async {
        isSubscribing.value = false;
        EasyLoading.dismiss();
        // 不管成功失败都清掉
        await alliterateBallot().holdPeroxideLivingroom();
        if (isSuccess) {
          EasyLoading.showSuccess("购买成功");
          EasyLoading.dismiss();

          closeCurrentPage();
        }
      },
      (curStatus) {
        isSubscribing.value = false;
        EasyLoading.dismiss();
        //苹果付费成功
        print("苹果付费状态: $curStatus");
        if (curStatus == "PAY_SUCCESS") {
          print("苹果付费成功");
          EasyLoading.showSuccess("购买成功");
          EasyLoading.dismiss();
          TraceProcess.subAciton(
            5,
            productName,
            templateId,
            originFromPosition,
            productId,
            topID,
          );
          return;
        }
        if (curStatus == "PAY_CANCELED") {
          print("苹果付费取消");
          EasyLoading.showError("取消购买");
          EasyLoading.dismiss();
          TraceProcess.subAciton(
            6,
            productName,
            templateId,
            originFromPosition,
            productId,
            topID,
          );
          return;
        }
        TraceProcess.subAciton(7, productName, templateId, originFromPosition, productId, topID);
        return;
      },
      pushoutEvenMorse: true,
    );
  }

  /// 处理选中逻辑
  void onChecked() {
    // TODO: 处理选中逻辑
    print('选中逻辑');
    data.pickPocatelloBillet();
    isCheckSelected.value = data.getwnKisserChairman.value;

    TraceProcess.subAciton(2, productName, templateId, originFromPosition, productId, topID);
  }

  /// 处理服务协议逻辑
  void onServiceProtocol() {
    // TODO: 处理服务协议逻辑
    print('服务协议逻辑');
    WebTool.tomember();
  }

  /// 处理自动续费协议逻辑
  void onAutoRenewalProtocol() {
    // TODO: 处理自动续费协议逻辑
    print('自动续费协议逻辑');
    WebTool.toAuto();
  }

  /// 关闭当前页面
  void closeCurrentPage() async {
    TraceProcess.subAciton(8, productName, templateId, originFromPosition, productId, topID);

    if (isFromAuto) {
      Get.offAllNamed(RouteName.tabMain);
      return;
    }
    // 检查路由栈
    if (Get.routing.current != Get.routing.previous ||
        Get.previousRoute.isNotEmpty) {
      // 有前一个页面，正常返回
      Get.back();
    } else {
      // 路由栈为空，跳转到主页面
      await Get.offAllNamed(RouteName.tabMain);
    }
  }

  /// 恢复购买
  void recoverPurchase() {
    print('恢复购买');
    EasyLoading.show();
    isSubscribing.value = true;
    TraceProcess.subAciton(9, productName, templateId, originFromPosition, productId, topID);
    alliterateBallot().enthroneContactprint((isSuccess) async {
      isSubscribing.value = false;
      await alliterateBallot().holdPeroxideLivingroom();
      if (isSuccess) {
        print("恢复购买成功");
        EasyLoading.showSuccess("恢复购买成功");
        EasyLoading.dismiss();
      } else {
        EasyLoading.showError("恢复购买失败");
        print("恢复购买失败");
        EasyLoading.dismiss();
      }
    }, pushoutEvenMorse: true);
  }
}
