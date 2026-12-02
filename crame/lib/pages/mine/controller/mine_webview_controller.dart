import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MineWebViewController extends GetxController {
  late final WebViewController webViewController;

  final RxString pageTitle = ''.obs;
  final RxInt progress = 0.obs;
  final RxBool isLoading = true.obs;
  final RxString url = ''.obs;
  final RxBool isLocalAsset = false.obs;

  MineWebViewController() {
    // 从路由参数获取标题和URL
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      pageTitle.value = arguments['title'] ?? '';
      url.value = arguments['url'] ?? 'https://www.baidu.com';
      isLocalAsset.value = arguments['isLocalAsset'] ?? false;
    } else {
      pageTitle.value = '';
      url.value = 'https://www.baidu.com';
      isLocalAsset.value = false;
    }

    // 初始化 WebViewController
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progressValue) {
            progress.value = progressValue;
          },
          onPageStarted: (String url) {
            isLoading.value = true;
            progress.value = 0;
          },
          onPageFinished: (String url) {
            isLoading.value = false;
            progress.value = 100;
            // 获取页面标题
          },
          onWebResourceError: (WebResourceError error) {
            print('WebView加载错误: ${error.description}');
            isLoading.value = false;
          },
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      );

    _loadInitialContent();
  }

  Future<void> _loadInitialContent() async {
    try {
      if (isLocalAsset.value) {
        final html = await rootBundle.loadString(url.value);
        await webViewController.loadHtmlString(html);
      } else {
        await webViewController.loadRequest(Uri.parse(url.value));
      }
    } catch (e) {
      print('WebView初始加载失败: $e');
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
