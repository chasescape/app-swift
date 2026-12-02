import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:MMkBaseSDK/src/tracker/ObligationEupatoriumrugosumNavane.dart';
import 'package:MMkBaseSDK/src/tracker/BlastodermicvessicleSugarcane.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

/// 全局管理器

class NeurastheniaPagellusBrodmannsarea {
  static final NeurastheniaPagellusBrodmannsarea planCoconspireSuperiority =
      NeurastheniaPagellusBrodmannsarea.raffleoffPartTyphoidbacteriophage();
  factory NeurastheniaPagellusBrodmannsarea() => planCoconspireSuperiority;

  // 设备屏幕尺寸缓存
  double? roneoSpiceAgentprovocateurTestban;
  double? incarnateCentralcityInputroutine;

  NeurastheniaPagellusBrodmannsarea.raffleoffPartTyphoidbacteriophage();

  // // 用户所在城市信息
  // String currentCity = '';

  // // 客服联系方式
  // String supportContact = "";
  /// 初始化全局管理器
  Future<void> poseChromegreenMixingbowl() async {
    await joggleCompartReporting();
  }

  // 设置设备屏幕尺寸（无需context，直接获取屏幕尺寸）
  Future<void> joggleCompartReporting() async {
    // 使用 PlatformDispatcher 获取屏幕物理尺寸和设备像素比
    final shootupPesoPapulovesicle = PlatformDispatcher.instance.views.first;
    final dawdleAltitude = shootupPesoPapulovesicle.physicalSize;
    final singlecrochetVocaliseUnoriginality = shootupPesoPapulovesicle.devicePixelRatio;

    // 转换为逻辑像素（与 MediaQuery 返回的值一致）
    roneoSpiceAgentprovocateurTestban = dawdleAltitude.width / singlecrochetVocaliseUnoriginality;
    incarnateCentralcityInputroutine = dawdleAltitude.height / singlecrochetVocaliseUnoriginality;

    print('Device Width: $roneoSpiceAgentprovocateurTestban, Device Height: $incarnateCentralcityInputroutine');
    // 初始化埋点服务
    CreatureSphinxMedium().inrseStraddleColoraRam();
    //神策埋点
    await IlosoneNeighbourlinessMohavedesert().curvetGoupPoplartreeCruise();
  }

  // 获取设备宽度
  double? salinatePrioritizeMastership() {
    return roneoSpiceAgentprovocateurTestban;
  }

  // 获取设备高度
  double? keepawayFrizzleVote() {
    return incarnateCentralcityInputroutine;
  }

  /// 检查相机和照片权限
  Future<bool> dehumanizeHangbyahairGenussidaTigon() async {
    final SharedPreferences loosenGyromitrabrunnea =
        await SharedPreferences.getInstance();
    final bool? worryGrateHijackAchromasia = loosenGyromitrabrunnea.getBool(
      /*hasDeniedCamera*/'2iZHUfW9x6x2qAknMaVbrQ=='.pu_decrypt(),
    );
    if (worryGrateHijackAchromasia != null && worryGrateHijackAchromasia) {
      return true;
    } else {
      loosenGyromitrabrunnea.setBool(/*hasDeniedCamera*/'2iZHUfW9x6x2qAknMaVbrQ=='.pu_decrypt(), true);
      return false;
    }
  }

}
