import 'dart:convert';

import 'package:ttfluttersdk/pages/module_detail/model/module_template_detail_model.dart';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class ModuleDetailService {
  getTemplateDetail({String categoryId = "1", templateId}) async {
    Map<String, dynamic> params = {
      "data": {'categoryId': categoryId, "mainId": templateId},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.templteDetail, params);

    final recordData = moduleDetailRecordFromJson(re1.backData);

    return recordData;
  }

  /// 判断是否需要弹去绑定手机弹窗
  getShowLoginInfo() async {
    final re1 = await BridgeTool().getRequest(AppiUrl.isShowLoginDialog);

    final recordData = jsonDecode(re1.backData);
    var display = false;
    try {
      Map<String, dynamic>? configsMap;
      if (recordData['configs'] != null) {
        configsMap = jsonDecode(recordData['configs']);
      }
      display = configsMap?['display'] ?? false;
    } catch (e) {
      display = false; // 如果发生错误，设置默认值
    }

    return display;
  }

  /// 判断是否必须绑定才能合成
  getMustBindInfo() async {
    final re1 = await BridgeTool().getRequest(AppiUrl.mustBindCanMerge);

    final recordData = jsonDecode(re1.backData);
    var display = false;
    try {
      Map<String, dynamic>? configsMap;
      if (recordData['configs'] != null) {
        configsMap = jsonDecode(recordData['configs']);
      }
      display = configsMap?['display'] ?? false;
    } catch (e) {
      display = false; // 如果发生错误，设置默认值
    }

    return display;
  }

  /// 判断是否展示tab页 展示第几个
  getTabInfo() async {
    final re1 = await BridgeTool().getRequest(AppiUrl.tabC);

    final recordData = jsonDecode(re1.backData);
    print('[getTabInfo]recordData: $recordData');
    var display = false;
    try {
      Map<String, dynamic>? configsMap;
      if (recordData['configs'] != null) {
        configsMap = jsonDecode(recordData['configs']);
      }
      display = configsMap?['display'] ?? false;
    } catch (e) {
      display = false; // 如果发生错误，设置默认值
    }

    return display;
  }

  /// 判断是否有绑定才能合成
  getPhoneBindInfo() async {
    final re1 = await BridgeTool().postRequest(AppiUrl.checkPhoneBind, {});

    final recordData = jsonDecode(re1.backData);

    return recordData['hasBind'] ?? false;
  }
}
