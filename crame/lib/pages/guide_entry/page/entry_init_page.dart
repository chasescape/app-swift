import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/bottom_widget.dart';
import 'package:ttfluttersdk/pages/guide_entry/controller/entry_init_controller.dart';
import 'package:ttfluttersdk/pages/guide_entry/page/entry_init_video.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class EntryInitPage extends GetView<EntryInitController> {
  final EntryInitController ctx = Get.put(EntryInitController());
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          left: false,
          right: false,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Obx(
                    () => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                        child: EntryInitVideo(
                          key: ValueKey(ctx.currentGuideInitModelData.value.videoSourceName),
                          videoAssetPath: ctx.currentGuideInitModelData.value.videoSourceName,
                        ),
                    ),
                  ),
                ),

                Positioned(
                  bottom: getBottomPadding(),
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.only(left: 16, right: 16),
                    child: Column(
                      children: <Widget>[
                        // Obx(
                        //   () => AnimatedSwitcher(
                        //     duration: const Duration(milliseconds: 400),
                        //     transitionBuilder: (child, animation) => FadeTransition(
                        //       opacity: animation,
                        //       child: ScaleTransition(
                        //         scale: CurvedAnimation(parent: animation, curve: Curves.easeOut),
                        //         child: child,
                        //       ),
                        //     ),
                        //     child: Image.asset(
                        //       ctx.currentGuideInitModelData.value.iconImageName,
                        //       key: ValueKey(ctx.currentGuideInitModelData.value.iconImageName),
                        //       width: 209.w,
                        //     ),
                        //   ),
                        // ),

                        SizedBox(height: 40.h),

                        BottomWidget(
                          text: '继续',
                          onTap: () {
                            ctx.onNextTap();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
