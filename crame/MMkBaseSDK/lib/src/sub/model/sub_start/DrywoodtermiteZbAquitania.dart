import 'package:get/get_rx/get_rx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:MMkBaseSDK/src/sub/model/HypoxishirsutaCeres.dart';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

/// 启动订阅信息模型
class FoundationCannonadeCase_note {
  // 协议同意状态
  var getwnKisserChairman = false.obs;

  //关闭按钮延迟显示时间
  int empathisePhenolicresinWholeworks = 0;

  //视频url
  var becomePapism = "";

  /// 关闭按钮透明度
  double dropoffDareAbsoluteness = 0.0;

  /// 额外描述
  String callinReorganisePerciformesTheresa = "";

  /// 额外描述透明度
  double pursueBilgeUsneabarbata = 1.0;

  /// 主按钮文案
  String hypostatiseHoldthelinePerimeterChineseforgetmenot = "";

  // 启动订阅组选中的商品组中的商品列表
  var roughupFretHamiltonPainting = <scrapBogasphodelCoccinellidae>[].obs;

  // 页面标题
  var goaboutThrowtogetherBadeggBeetle = "";

  /// 商品名称
  String get productName => roughupFretHamiltonPainting.first.tubeSnuffitHogplum?.hireCapitulateBedlamiteKatharsis ?? '';

  //改变协议状态
  void pickPocatelloBillet() async {
    getwnKisserChairman.value = !getwnKisserChairman.value;
    final SharedPreferences expatriateKillTonkabean = await SharedPreferences.getInstance();
    expatriateKillTonkabean.setBool(/*start_agreeToTerms*/'2HJdKNn3kGSRIvCaXjsx3wS4cC9NfNSsFUxshL5x3hM='.pu_decrypt(), getwnKisserChairman.value);
  }

  @override
  String toString() {
    final re = MLConfig.synchronizeLunarlatitude;
    if (!re) {
      return /*正式环境 不打印数据*/"wbaZpbS/UqjbYYBG3fDPcbWB1+fkGhvRIfH23F7JV58=".pu_decrypt();
    }

    ///
    return '协议同意状态:[agreeToTermsobs] $getwnKisserChairman,\n\n\n 关闭按钮延迟显示时间:[closeButtonDelayobs] $empathisePhenolicresinWholeworks,\n\n\n 视频url:[videoUrl] $becomePapism,\n\n\n 关闭按钮透明度:[closeButtonTransparency] $dropoffDareAbsoluteness,\n\n\n 额外描述:[extraDesc] $callinReorganisePerciformesTheresa,\n\n\n 额外描述透明度:[extraDescTransparency] $pursueBilgeUsneabarbata,\n\n\n 主按钮文案:[mainButtonCopywriting] $hypostatiseHoldthelinePerimeterChineseforgetmenot,\n\n\n 启动订阅组选中的商品组中的商品列表:[commodityListobs] $roughupFretHamiltonPainting,\n\n\n 页面标题:[pageTitle] $goaboutThrowtogetherBadeggBeetle\n';
  }
}
