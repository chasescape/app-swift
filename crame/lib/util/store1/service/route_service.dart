import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class RouteService {
  static Future<void> dingUploadRouteInfo({String msg = '1s'}) async {
    if (mlIsReView) {
      return;
    }

    try {
      Map<String, dynamic> params = {
        "data": {'content': msg},
      };
      await BridgeTool().postRequest(AppiUrl.obsLpFindBook, params);
      // 可选：如果需要处理返回结果，可以使用：
      // final re1 = await BridgeTool().postRequest(AppiUrl.obsLpFindBook, params);
      // print('路由信息上传结果: ${re1.backData}');
    } catch (e) {
      // 静默处理错误，避免影响主流程
      print('路由信息上传失败: $e');
    }
  }
}
