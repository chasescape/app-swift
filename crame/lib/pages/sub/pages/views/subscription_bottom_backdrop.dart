import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shared decorative background for both subscription entry pages.
class SubscriptionBottomBackdrop extends StatelessWidget {
  const SubscriptionBottomBackdrop({super.key, this.showDots = true});

  final bool showDots;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      // 原图为 1170 × 1143，按屏幕宽度等比缩放并贴底。
      height: MediaQuery.sizeOf(context).width * 1143 / 1170,
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/entry/subscription_video_mask.png',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
            if (showDots)
              Positioned(
                left: -80.w,
                bottom: -45.h,
                child: Opacity(
                  opacity: 0.18,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.35, 1],
                      colors: [Colors.transparent, Colors.white, Colors.white],
                    ).createShader(bounds),
                    child: Image.asset(
                      'assets/entry/sub_bottom_dots.png',
                      width: 300.w,
                      height: 300.w,
                      color: const Color(0xFFFF7194),
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
