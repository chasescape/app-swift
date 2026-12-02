import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/history_record/service/history_record_service.dart';

class HistoryRecordController extends GetxController {
  var isEditing = false.obs; // 是否处于编辑状态
  var selectedItems = [].obs; // 选中的项的索引集合

  /* 列表 & 分页 - 保留用于兼容 */
  final historyRecord = [].obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  var _page = 1.obs;

  @override
  void onInit() async {
    super.onInit();
    await loadFirstPage();
  }

  void toggleEditing() {
    isEditing.toggle();
    if (!isEditing.value) {
      selectedItems.clear(); // 退出编辑状态时清除选中项
    }
  }

  void toggleSelection(Map item) {
    if (isEditing.value) {
      final index = selectedItems.indexWhere(
        (selectedItem) => selectedItem['requestId'] == item['requestId'],
      );
      if (index != -1) {
        // 如果已经选中，移除该项
        selectedItems.removeAt(index);
      } else {
        // 如果未选中，添加该项
        selectedItems.add(item);
      }
      selectedItems.refresh();
    }
  }

  Map<String, List<dynamic>> getSelectedItemsData() {
    List<dynamic> requestIds = [];
    List<dynamic> currents = [];

    for (var item in selectedItems) {
      requestIds.add(item['requestId']);
      currents.add(item['current']);
    }

    return {'requestId': requestIds, 'current': currents};
  }

  void removeSelectedItems() {
    final requestIdsToRemove = selectedItems
        .map((item) => item['requestId'])
        .toList();
    historyRecord.removeWhere(
      (item) => requestIdsToRemove.contains(item['requestId']),
    );
    isEditing.toggle();
    selectedItems.clear(); // 清空选中项
  }

  String getMp4Url(String picUrl) {
    var url = picUrl;
    if (picUrl.contains('.mp4')) {
      url = '$url?x-oss-process=video/snapshot,t_0,m_fast'; // mp4链接加后缀链接变图片
    }

    return url;
  }

  /* 第一页 / 下拉刷新 */
  Future<void> loadFirstPage() async {
    _page.value = 1;
    hasMore(true);
    await _fetchPage();
  }

  /* 滑到底加载更多 */
  Future<void> loadMore() async {
    if (isLoading.value || !hasMore.value) return;
    _page++;
    await _fetchPage();
  }

  /* 统一拿模板数据 */
  Future<void> _fetchPage() async {
    isLoading(true);
    var model = await HistoryRecordService().getHistoryRecord(
      pageNo: _page.value,
    );

    final list = model["records"];
    final current = model["current"] as int;
    final newList = list.map((item) {
      return {
        ...item, // 保留原有属性
        "current": current, // 添加 current 属性
      };
    }).toList();
    var newRecordList = historyRecord;
    if (_page.value == 1) {
      newRecordList.assignAll(newList);
    } else {
      newRecordList.addAll(newList);
    }
    hasMore(newList.length == 10);
    isLoading(false);
    historyRecord.value = newRecordList.toList();
    historyRecord.refresh();
  }

  Future<void> delRecord() async {
    var model = await HistoryRecordService().delHistoryRecord(
      selectedItem: getSelectedItemsData(),
    );
    // model删除成功为true
    if (model) {
      removeSelectedItems();
      EasyLoading.showSuccess("删除成功！");
    } else {
      EasyLoading.showError("删除失败！");
    }
  }
}
