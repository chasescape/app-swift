import 'package:ttfluttersdk/pages/module/model/module_category_model.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class ModuleService {
  getCategoryData({int type = 6}) async {
    Map<String, dynamic> params = {
      "data": {'type': type},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.categoryUrl, params);

    final model = moduleCategoryModelFromJson(re1.backData.toString());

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

    final recordData = moduleTemplateModelFromJson(re1.backData.toString());

    return recordData;
  }
}
