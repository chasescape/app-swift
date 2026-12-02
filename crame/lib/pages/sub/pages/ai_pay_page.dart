import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/video_player_widget.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_pay_page_controller.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/ai_pay_content_widget.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/bo_protocol_widget.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class AiPayPage extends GetView<AiPayPageController> {
  AiPayPage({super.key});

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
              /// 视频背景区域
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Obx(
                  () => VideoPlayerWidget(
                    key: ValueKey(controller.videoUrlString.value),
                    videoUrl: controller.videoUrlString.value,
                    autoPlay: true,
                    looping: true,
                    muted: false,
                  ),
                ),
              ),

              /// 顶部导航栏
              Positioned(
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
              ),

              /// 主要内容区域
              Positioned(
                left: 0,
                right: 0,
                bottom: getBottomPadding(),
                child: Container(
                  color: Colors.transparent,
                  child: AiPayContentWidget(),
                ),
              ),

              // 续费说明
              bottomWidget(),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                child: Obx(
                  () => Visibility(
                    visible: controller.isSubscribing.value,
                    replacement: SizedBox.shrink(),
                    child: Container(
                      color: Colors.transparent,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Positioned bottomWidget() {
    return Positioned(
      right: 0,
      left: 0,
      bottom: 0,
      height: getBottomPadding(),
      child: Container(
        child: Column(
          children: <Widget>[
            SizedBox(height: 8.h),
            Obx(
              () => Opacity(
                opacity: controller.extraDescriptionTransparency.value,
                child: Text(
                  controller.extraDescriptionString.value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorExten.fromHex('#070707').withOpacity(0.4),
                  ),
                ),
              ),
            ),

            /// 协议勾选框
            Obx(
              () => BoProtocolWidget(
                isSubModel: false,
                isChecked: controller.isCheckSelected.value,
                onChecked: () {
                  controller.toggleAgreement();
                },
                onServiceProtocol: () {
                  controller.onServiceProtocol();
                },
                onAutoRenewalProtocol: () {
                  controller.onAutoRenewalProtocol();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
