import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/bottom_widget.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_sub_page_controller.dart';
import 'package:ttfluttersdk/pages/sub/model/ai_feature_item_model.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

/// A 组旧样式订阅内容。
class AiContentWidgetA extends GetView<AiSubPageController> {
  const AiContentWidgetA({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 12.h,
                  bottom: 0.h,
                ),
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.white, width: 1.w),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: controller.featureList
                            .map((item) => _buildFeatureItem(item))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '距离新用户优惠结束还有',
                style: TextStyle(fontSize: 14.sp, color: Colors.black),
              ),
              SizedBox(width: 8.w),
              Obx(
                () => Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: ColorExten.fromHex('#FFE4CC'),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    controller.countdownText.value,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorExten.fromHex('#FF6B00'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Obx(
            () => BottomWidget(
              text: controller.buttonTextString.value,
              onTap: controller.onContinueTap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(AiFeatureItemModel item) {
    final content = Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: item.isTitle
          ? Text(
              item.text,
              style: TextStyle(
                fontSize: 22.sp,
                color: HexColor('#CC220B0F'),
                fontWeight: FontWeight.bold,
              ),
            )
          : Row(
              children: [
                if (item.isHasXing) ...[
                  Image.asset('assets/entry/g_gou.png', width: 20.w, height: 20.w),
                  SizedBox(width: 8.w),
                ],
                Expanded(
                  child: Text(
                    item.text,
                    style: TextStyle(fontSize: 14.sp, color: Colors.black87),
                  ),
                ),
              ],
            ),
    );
    if (!item.isExtra) return content;
    return Opacity(
      opacity: controller.extraDescriptionTransparency.value
          .clamp(0, 1)
          .toDouble(),
      child: content,
    );
  }
}
