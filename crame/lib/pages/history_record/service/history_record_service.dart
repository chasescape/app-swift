import 'dart:convert';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class HistoryRecordService {
  getHistoryRecord({required int pageNo}) async {
    Map<String, dynamic> params = {
      "data": {"pageNo": pageNo, "pageSize": "10"},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.mlRecord, params);

    final recordData = jsonDecode(re1.backData);

    return recordData;
  }

  delHistoryRecord({required selectedItem}) async {
    Map<String, dynamic> params = {
      "data": selectedItem,
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.mlDelRecord, params);

    final recordData = jsonDecode(re1.backData);

    return recordData;
  }
}
