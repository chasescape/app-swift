import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/history_record/controller/history_record_controller.dart';

class HistoryRecordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HistoryRecordController>(() => HistoryRecordController());
  }
}

