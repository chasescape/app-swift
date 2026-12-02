import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ttfluttersdk/pages/sub/model/ai_feature_item_model.dart';

/// 两种订阅入口共用的权益卡片。
class SubscriptionBenefitsCard extends StatelessWidget {
  const SubscriptionBenefitsCard({
    super.key,
    required this.features,
  });

  static const String _title = '✨一键制作精美AI视频';

  final List<AiFeatureItemModel> features;

  @override
  Widget build(BuildContext context) {
    final benefits = features.where(
      (item) => !item.isExtra && item.text.isNotEmpty,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Image.asset(
                  'assets/entry/sub_feature_art.png',
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 30.h,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'AlimamaFangYuanTiVF',
                          fontVariations: const [
                            FontVariation('wght', 700),
                            FontVariation('BEVL', 100),
                          ],
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          height: 30 / 22,
                          color: const Color(0xCC220B0F),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  ...benefits.map(_buildBenefit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefit(AiFeatureItemModel item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.isHasXing || item.isTitle) ...[
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Image.asset(
                'assets/entry/g_gou.png',
                width: 16.w,
                height: 16.w,
              ),
            ),
            SizedBox(width: 8.w),
          ],
          Flexible(
            child: Text(
              item.text,
              style: TextStyle(
                fontFamily: 'PingFang SC',
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                height: 20 / 14,
                color: const Color(0xCC220B0F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
