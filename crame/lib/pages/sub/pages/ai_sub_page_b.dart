import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_sub_page_controller.dart';
import 'package:ttfluttersdk/common_widget/video_player_widget.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/ai_content_widget.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/bo_protocol_widget.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/subscription_bottom_backdrop.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class AiSubPageB extends GetView<AiSubPageController> {
  AiSubPageB({super.key});

  AiSubPageController controller = Get.put(AiSubPageController());

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 阻止系统返回按钮
      child: Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          left: false,
          right: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Positioned.fill(
              //   child: Image.asset('assets/entry/text.png', fit: BoxFit.cover),
              // ),

              /// 视频区域
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Obx(
                  () => Visibility(
                    visible: controller.videoUrlStr.value.isNotEmpty,
                    replacement: SizedBox.shrink(),
                    child: VideoPlayerWidget(
                      key: ValueKey(
                        controller.videoUrlStr.value,
                      ), // 使用key强制重建，确保URL变化时重新初始化
                      videoUrl: controller.videoUrlStr.value,
                      autoPlay: true,
                      looping: true,
                      muted: false,
                    ),
                  ),
                ),
              ),

              const SubscriptionBottomBackdrop(),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 181.h,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.069, 0.489],
                        colors: [
                          Color(0xFFFFFFFF),
                          Color(0x00FFFFFF),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              topSection(context),
              extraDescriptionSection(),
              middleSection(),
              proSection(),

              loadingSection(),
            ],
          ),
        ),
      ),
    );
  }

  /// 加载中区域
  Positioned loadingSection() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: Obx(
        () => Visibility(
          visible: controller.isSubscribing.value,
          replacement: SizedBox.shrink(),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.transparent,
          ),
        ),
      ),
    );
  }

  /// 协议区域
  Positioned proSection() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: getBottomPadding(),
      child: Obx(
        () => Padding(
          padding: EdgeInsets.only(top: 12),
          child: BoProtocolWidget(
            isChecked: controller.isCheckSelected.value,
            isSubModel: true,
            onChecked: () {
              controller.onChecked();
            },
            onServiceProtocol: () {
              controller.onServiceProtocol();
            },
            onAutoRenewalProtocol: () {
              controller.onAutoRenewalProtocol();
            },
          ),
        ),
      ),
    );
  }

  /// 顶部额外描述，叠在视频和白色渐变上。
  Positioned extraDescriptionSection() {
    return Positioned(
      top: 79.h,
      left: 48.w,
      right: 48.w,
      child: IgnorePointer(
        child: Column(
          children: [
            Text(
              '魅力相机',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            Obx(
              () => Opacity(
                opacity: controller.extraDescriptionTransparency.value
                    .clamp(0, 1)
                    .toDouble(),
                child: Text(
                  controller.extraDescriptionString.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    height: 22.5 / 12,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 中间区域
  Positioned middleSection() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: getBottomPadding(),
      child: Container(color: Colors.transparent, child: AiContentWidget()),
    );
  }

  /// 顶部区域
  Positioned topSection(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 0,
      right: 0,
      height: 48,
      child: Container(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              margin: EdgeInsets.only(left: 16.w),
              child: GestureDetector(
                onTap: () {
                  controller.closeCurrentPage();
                },
                behavior: HitTestBehavior.opaque, // 确保整个区域可点击
                child: Obx(
                  () => Visibility(
                    visible: controller.isShowCloseButton.value,
                    replacement: SizedBox.shrink(),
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
              onTap: () {
                controller.recoverPurchase();
              },
              child: Image.asset(
                'assets/entry/g_reco.png',
                height: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
