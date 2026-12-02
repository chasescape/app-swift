import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class FaceContentWidget extends GetView<FaceControPageController> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        child: Stack(
          fit: StackFit.expand,
          children: [
            /// 固定层  最原始的图层
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: CachedNetworkImage(
                imageUrl: test_face_url,
                fit: BoxFit.cover,
              ),
            ),

            /// 第一层图片 原始图片url加载
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: Obx(
                () => Visibility(
                  visible:
                      controller.bottomImgeUrl.value.isNotEmpty &&
                      !controller.isLongPressing.value,
                  child: CachedNetworkImage(
                    imageUrl: controller.bottomImgeUrl.value,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            /// 第二层 远程处理之后的url加载
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: Obx(
                () => Visibility(
                  // 如果正在长按，隐藏 topImgeUrl；否则正常显示
                  visible:
                      controller.topImgeUrl.value.isNotEmpty &&
                      !controller.isLongPressing.value,
                  child: AICacheImage(
                    cachedImageUrl: controller.topImgeUrl.value,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              height: 57,
              child: Container(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        controller.onRecoverTap();
                      },
                      child: Image.asset(
                        'assets/control/c_recover1.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    GestureDetector(
                      onLongPressStart: (_) {
                        controller.onBiLongPressStart();
                      },
                      onLongPressEnd: (_) {
                        controller.onBiLongPressEnd();
                      },
                      onTap: () {
                        controller.onBiTap();
                      },
                      child: Image.asset(
                        'assets/control/c_bi.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
