import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/video_player_widget.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_sub_page_controller.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/ai_content_widget_a.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/bo_protocol_widget.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/subscription_bottom_backdrop.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

/// A 组旧样式订阅页。
class AiSubPageA extends GetView<AiSubPageController> {
  AiSubPageA({super.key});

  @override
  final AiSubPageController controller = Get.put(AiSubPageController());

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          top: false,
          bottom: false,
          left: false,
          right: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Obx(
                  () => Visibility(
                    visible: controller.videoUrlStr.value.isNotEmpty,
                    replacement: const SizedBox.shrink(),
                    child: VideoPlayerWidget(
                      key: ValueKey(controller.videoUrlStr.value),
                      videoUrl: controller.videoUrlStr.value,
                      autoPlay: true,
                      looping: true,
                      muted: false,
                    ),
                  ),
                ),
              ),
              const SubscriptionBottomBackdrop(showDots: false),
              topSection(context),
              middleSection(),
              proSection(),
              loadingSection(),
            ],
          ),
        ),
      ),
    );
  }

  Positioned loadingSection() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: Obx(
        () => Visibility(
          visible: controller.isSubscribing.value,
          replacement: const SizedBox.shrink(),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.transparent,
          ),
        ),
      ),
    );
  }

  Positioned proSection() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: getBottomPadding(),
      child: Obx(
        () => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: BoProtocolWidget(
            isChecked: controller.isCheckSelected.value,
            isSubModel: true,
            onChecked: controller.onChecked,
            onServiceProtocol: controller.onServiceProtocol,
            onAutoRenewalProtocol: controller.onAutoRenewalProtocol,
          ),
        ),
      ),
    );
  }

  Positioned middleSection() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: getBottomPadding(),
      child: const ColoredBox(
        color: Colors.transparent,
        child: AiContentWidgetA(),
      ),
    );
  }

  Positioned topSection(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 0,
      right: 0,
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            margin: EdgeInsets.only(left: 16.w),
            child: GestureDetector(
              onTap: controller.closeCurrentPage,
              behavior: HitTestBehavior.opaque,
              child: Obx(
                () => Visibility(
                  visible: controller.isShowCloseButton.value,
                  replacement: const SizedBox.shrink(),
                  child: Opacity(
                    opacity: controller.isCloseAlpha.value,
                    child: Image.asset(
                      'assets/entry/g_close.png',
                      width: 40.w,
                      height: 40.w,
                    ),
                  ),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: controller.recoverPurchase,
            child: Image.asset(
              'assets/entry/g_reco.png',
              height: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}
