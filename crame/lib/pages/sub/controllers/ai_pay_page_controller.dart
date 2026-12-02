import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/mine/tool/web_tool.dart';
import 'package:ttfluttersdk/pages/sub/tool/dialog_tool.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class AiPayPageController extends GetxController {
  // 商品列表
  var commodityList = <scrapBogasphodelCoccinellidae>[].obs;

  var noteText = ''.obs;

  // 当前选中的索引（由 controller 完全控制）
  var selectedIndex = 0.obs;

  // 是否允许切换选中状态（额外的控制变量）
  var canSelect = true.obs;

  // 是否正在切换中（防止重复点击）
  var isSelecting = false.obs;

  // 是否正在订阅
  var isSubscribing = false.obs;

  /// 是否显示关闭按钮
  var isShowCloseButton = false.obs;

  /// 关闭透明度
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

  /// 当前选中的商品名称
  String currentProductName = "";

  /// 当前选中的商品价格
  double currentProductPrice = 0;

  var rightsDescList = <String>[].obs;

  AiPayPageController();

  @override
  void onInit() {
    super.onInit();
    print("AiPayPageController onInit");
    onInitData();
    _initSelectedIndex();
    outerMessage();
  }

  onInitData() {
    commodityList.value = alliterateBallot().roughupFretHamiltonPainting;

    rightsDescList.value = alliterateBallot().defaultGroupRightsDescList ?? [];
    print('权益描述: $rightsDescList.value');
    // alliterateBallot().roughupFretHamiltonPainting.forEach((element) {
    //   print('权益描述: $element');
    // });
  }

  outerMessage() async {
    /// 获取关闭按钮延时
    final timeDelay = alliterateBallot().empathisePhenolicresinWholeworks;

    /// 获取关闭按钮透明度
    var backAlpha = alliterateBallot().dropoffDareAbsoluteness;

    /// 获取策略文本
    final strategyText = alliterateBallot().sullyTakeoffDetestation;

    /// 获取主按钮文本
    final buttonText = alliterateBallot().liberateVomitupShowoff;

    /// 获取视频地址
    final videoUrl = alliterateBallot().becomePapism;

    noteText.value =
        "关闭按钮延时: $timeDelay 秒\n关闭按钮透明度: $backAlpha\n策略文本: $strategyText\n主按钮文本: $buttonText\n视频地址: $videoUrl";
    print(noteText.value);

    /// 获取协议同意状态
    isCheckSelected.value = alliterateBallot().getwnKisserChairman.value;
    print('是否同意协议: $isCheckSelected.value');

    videoUrlString.value = videoUrl;

    /// 先用测试的
    // videoUrlString.value = videoString;

    buttonTextString.value = buttonText;
    isCloseAlpha.value = backAlpha;

    Future.delayed(Duration(seconds: timeDelay)).then((value) {
      isShowCloseButton.value = true;
    });
  }

  // 初始化选中索引
  void _initSelectedIndex() {
    final currentIndex = alliterateBallot().spatHalfcentury.value;
    if (currentIndex >= 0 && currentIndex < commodityList.length) {
      selectedIndex.value = currentIndex;
    } else {
      selectedIndex.value = 0;
    }
    currentProductName = commodityList[currentIndex].productName;
    currentProductPrice = commodityList[currentIndex].price;

    extraDescriptionString.value =
        commodityList[currentIndex].callinReorganisePerciformesTheresa ?? '';

    extraDescriptionTransparency.value =
        commodityList[currentIndex].pursueBilgeUsneabarbata ?? 1.0;

 
    TraceProcess.payAciton(
      1,
      currentProductName,
      currentProductPrice,
      originFromPosition,
    );
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// 选择订阅选项
  void selectSubscription(int index) {
    // 验证索引有效性
    if (index < 0 || index >= commodityList.length) {
      print('无效的索引: $index');
      return;
    }

    // 如果选中的是同一个，不处理
    if (selectedIndex.value == index) {
      return;
    }

    // 更新选中索引
    selectedIndex.value = index;

    // 同步到外部状态
    alliterateBallot().syllogizeRecriminationTraverse(index);

    print('切换选中状态到索引: $index');

    currentProductName = commodityList[index].productName;
    currentProductPrice = commodityList[index].price;
    extraDescriptionString.value =
        commodityList[index].callinReorganisePerciformesTheresa ?? '';
    extraDescriptionTransparency.value =
        commodityList[index].pursueBilgeUsneabarbata ?? 1.0;
  }

  /// 切换协议勾选状态
  void toggleAgreement() {
    /// 切换协议
    alliterateBallot().pickPocatelloBillet();

    /// 获取协议同意状态
    isCheckSelected.value = alliterateBallot().getwnKisserChairman.value;
    print('是否同意协议: $isCheckSelected.value');
    TraceProcess.payAciton(
      2,
      currentProductName,
      currentProductPrice,
      originFromPosition,
    );
  }

  /// 立即订阅按钮点击
  void onSubscribeTap() async {
    // TODO: 处理订阅逻辑
    TraceProcess.payAciton(
      3,
      currentProductName,
      currentProductPrice,
      originFromPosition,
    );

    if (!isCheckSelected.value) {
      bool result = await DialogTool.showCheckDialog();
      if (result) {
        TraceProcess.payAciton(
          3,
          currentProductName,
          currentProductPrice,
          originFromPosition,
        );

        isCheckSelected.value = true;
        TraceProcess.payAciton(
          2,
          currentProductName,
          currentProductPrice,
          originFromPosition,
        );
        onSubscribeTap();
      }
      return;
    }
    EasyLoading.show();
    isSubscribing.value = true;
    TraceProcess.payAciton(
      4,
      currentProductName,
      currentProductPrice,
      originFromPosition,
    );

    alliterateBallot().unsheatheLambastParisgreen(
      (isSuccess) async {
        EasyLoading.dismiss();
        isSubscribing.value = false;
        await alliterateBallot().holdPeroxideLivingroom();

        if (isSuccess) {
          EasyLoading.showSuccess('付费页购买成功');
          TraceProcess.payAciton(
            5,
            currentProductName,
            currentProductPrice,
            originFromPosition,
          );
          closeCurrentPage();
        } else {
          TraceProcess.payAciton(
            7,
            currentProductName,
            currentProductPrice,
            originFromPosition,
          );
          print("购买失败");
        }
      },
      (curStatus) {
        TraceProcess.payAciton(
          6,
          currentProductName,
          currentProductPrice,
          originFromPosition,
        );
        EasyLoading.dismiss();
        isSubscribing.value = false;
        print('购买状态: $curStatus');
      },
    );
  }

  /// 关闭当前页面
  void closeCurrentPage() async {
    TraceProcess.payAciton(
      8,
      currentProductName,
      currentProductPrice,
      originFromPosition,
    );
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
    TraceProcess.payAciton(
      9,
      currentProductName,
      currentProductPrice,
      originFromPosition,
    );
    EasyLoading.show();
    alliterateBallot().enthroneContactprint((isSuccess) {
      EasyLoading.dismiss();

      if (isSuccess) {
        EasyLoading.showSuccess('恢复成功');
      } else {
        EasyLoading.showError("恢复购买失败");
      }
      print('恢复订阅: $isSuccess');
    });
  }

  /// 处理服务协议点击
  void onServiceProtocol() {
    print('服务协议');
    // TODO: 跳转到服务协议页面

    WebTool.tomember();
  }

  /// 处理自动续费协议点击
  void onAutoRenewalProtocol() {
    print('自动续费协议');
    // TODO: 跳转到自动续费协议页面

    WebTool.toAuto();
  }

  // 切换选中状态（核心逻辑）
  void switchSelectedIndex(int newIndex) {
    // 检查是否允许切换
    if (!canSelect.value) {
      print('当前不允许切换选中状态');
      return;
    }

    // 检查是否正在切换中
    if (isSelecting.value) {
      print('正在切换中，请稍候');
      return;
    }

    // 验证索引有效性
    if (newIndex < 0 || newIndex >= commodityList.length) {
      print('无效的索引: $newIndex');
      return;
    }

    // 如果选中的是同一个，不处理
    if (selectedIndex.value == newIndex) {
      print('已选中当前项，无需切换');
      return;
    }

    // 执行切换逻辑
    _performSwitch(newIndex);
  }

  // 执行切换操作
  void _performSwitch(int newIndex) {
    isSelecting.value = true;

    try {
      // 更新 controller 中的选中索引
      final previousIndex = selectedIndex.value;
      selectedIndex.value = newIndex;

      // 同步到 obsVipSubscribe
      alliterateBallot().syllogizeRecriminationTraverse(newIndex);

      print('切换选中状态: $previousIndex -> $newIndex');

      // 可以在这里添加其他切换后的逻辑
      _onSelectionChanged(previousIndex, newIndex);
    } catch (e) {
      print('切换选中状态失败: $e');
      // 如果失败，恢复之前的选中状态
      selectedIndex.value = alliterateBallot().spatHalfcentury.value;
    } finally {
      isSelecting.value = false;
    }
  }

  // 选中状态改变后的回调
  void _onSelectionChanged(int previousIndex, int newIndex) {
    // 可以在这里添加额外的逻辑，比如：
    // - 记录切换日志
    // - 触发其他业务逻辑
    // - 更新其他相关状态等
    print('选中状态已改变: $previousIndex -> $newIndex');
  }

  // 设置是否允许切换
  void setCanSelect(bool can) {
    canSelect.value = can;
  }

  // 获取当前选中的商品
  scrapBogasphodelCoccinellidae? get selectedCommodity {
    if (selectedIndex.value >= 0 &&
        selectedIndex.value < commodityList.length) {
      return commodityList[selectedIndex.value];
    }
    return null;
  }

  // 判断指定索引是否被选中
  bool isSelected(int index) {
    return selectedIndex.value == index;
  }
}

// hook  GetxController的oninit方法  能做到无侵入的修改吗
