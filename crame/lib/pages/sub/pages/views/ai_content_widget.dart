import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/bottom_widget.dart';
import 'package:ttfluttersdk/pages/sub/controllers/ai_sub_page_controller.dart';
import 'package:ttfluttersdk/pages/sub/pages/views/subscription_benefits_card.dart';

class AiContentWidget extends GetView<AiSubPageController> {
  const AiContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(
            () => SubscriptionBenefitsCard(
              features: controller.featureList.toList(),
            ),
          ),
          SizedBox(height: 24.h),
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
}
