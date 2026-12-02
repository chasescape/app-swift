import 'dart:convert';

import 'package:ttfluttersdk/pages/home/model/home_banner.dart';
import 'package:ttfluttersdk/pages/home/model/home_category_model.dart'
    as HomeCategoryModel;
import 'package:ttfluttersdk/pages/home/model/home_template_model.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class HomeService {
  getCategoryData({int type = 6}) async {
    Map<String, dynamic> params = {
      "data": {'type': type},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.categoryUrl, params);

    final model = HomeCategoryModel.homeCategoryModelFromJson(
      re1.backData.toString(),
    );

    return model;
  }

  getCategoryTemplateList({
    String categoryIdStr = "1",
    int pageNum = 1,
    int pageSize = 10,
  }) async {
    Map<String, dynamic> params = {
      "data": {'categoryId': categoryIdStr, 'pageNo': pageNum, 'pageSize': 20},
    };
    final re1 = await BridgeTool().postRequest(
      AppiUrl.templteDetailList,
      params,
    );

    final recordData = homeTemplateModelFromJson(re1.backData.toString());

    return recordData;
  }

  Future<BannerUsedModel> getBannerList() async {
    Map<String, dynamic> params = {"data": { "moduleType": 1 }};
    final re1 = await BridgeTool().postRequest(AppiUrl.bannerListUrl, params);

    print('banner.backData: ${re1.backData}');
    final recordData = bannerUsedModelFromJson(re1.backData.toString());

    return recordData;
  }
  Future<ModuleRecord> getSingleTemplateDetail({int id = 0}) async {
    Map<String, dynamic> params = {"data": { "mainId": id }};
    final re1 = await BridgeTool().postRequest(AppiUrl.singleTemplateDetailUrl, params);

    final recordData = ModuleRecord.fromJson(jsonDecode(re1.backData.toString()));

    return recordData;
  }
}
