import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:ttfluttersdk/pages/mine/controller/mine_webview_controller.dart';

class MineWebViewPage extends GetView<MineWebViewController> {
  const MineWebViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Obx(() => Text(
          controller.pageTitle.value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        )),
        centerTitle: true,
      ),
      body: SafeArea(
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            WebViewWidget(controller: controller.webViewController),
            // 进度条
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 2,
              child: Obx(() => Visibility(
                visible: controller.isLoading.value,
                child: LinearProgressIndicator(
                  value: controller.progress.value / 100.0,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF4F9A)),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }
}

