import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_pay_page_controller.dart';
import 'package:ttfluttersdk/pages/sub/model/ai_middle_model.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

/// 付费页面内容组件
class AiPayContentWidget extends GetView<AiPayPageController> {
  const AiPayContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 会员权益列表
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: Colors.black.withOpacity(0.1),
                    width: 1.w,
                  ),
                ),
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      ...controller.rightsDescList.map(
                        (element) => _buildFeatureItem(element),
                      ),
                      // SizedBox(height: 12.h),
                    ],
                  ),
                ),
              ),
              Spacer(),
            ],
          ),

          // 订阅选项列表
          Obx(
            () => ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                top: 14.h,
                bottom: 20.h,
              ), // 移除ListView默认的安全区间距
              itemCount: controller.commodityList.length,
              separatorBuilder: (context, index) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                final option = controller.commodityList[index];
                return Obx(
                  () => _buildSubscriptionCard(
                    index: index,
                    isSelected: controller.selectedIndex.value == index,
                    onTap: () => controller.selectSubscription(index),
                    commodity: option,
                  ),
                );
              },
            ),
          ),

          // 立即订阅按钮
          _buildSubscribeButton(),
        ],
      ),
    );
  }

  /// 构建权益项
  Widget _buildFeatureItem(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/entry/g_se_1.png', width: 20.w, height: 20.w),
        SizedBox(width: 12.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// 构建订阅选项卡片
  Widget _buildSubscriptionCard({
    required int index,
    required bool isSelected,
    required VoidCallback onTap,
    required scrapBogasphodelCoccinellidae commodity,
  }) {
    final aiMiddleModel = AiMiddleModel.fromCommodity(commodity);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 58,
            padding: EdgeInsets.only(left: 16, right: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isSelected
                    ? ColorExten.fromHex('#3D0042') // 紫色边框
                    : ColorExten.fromHex('#3D0042').withOpacity(0.1), // 灰色边框
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  aiMiddleModel.remakeName,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  aiMiddleModel.rightPriceDesc,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: -10.h,
              right: 0.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [HexColor("#FF7296"), HexColor("#FF7296")],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  // 5. 完全自定义四个角
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.r),
                    topRight: Radius.circular(18.r),
                    bottomLeft: Radius.circular(0.r),
                    bottomRight: Radius.circular(18.r),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/buling.png',
                      width: 14.w,
                      height: 14.w,
                    ),
                    Text(
                      aiMiddleModel.topMark,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 构建立即订阅按钮
  Widget _buildSubscribeButton() {
    return GestureDetector(
      onTap: controller.onSubscribeTap,
      child: Opacity(
        opacity: 1.0,
        child: Container(
          alignment: Alignment.center,
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ColorExten.fromHex('#3D0042'), // 深紫色
                ColorExten.fromHex('#831B67'), // 浅紫色
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Obx(
            () => Text(
              controller.buttonTextString.value,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
