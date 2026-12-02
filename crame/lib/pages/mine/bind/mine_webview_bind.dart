import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/mine/controller/mine_webview_controller.dart';

class MineWebViewBind implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MineWebViewController>(() => MineWebViewController());
  }
}


