import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// 微信视频美颜图文教程。
class WechatBeautyGuidePage extends StatelessWidget {
  const WechatBeautyGuidePage({super.key});

  static const _backgroundColor = Color(0xFFF7F8F9);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final screenWidth = MediaQuery.sizeOf(context).width;
    double dx(double design) => screenWidth * design / 375;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _backgroundColor,
      ),
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/home/wechat_guide_hero.png',
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    excludeFromSemantics: true,
                  ),
                  SizedBox(height: dx(14)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: dx(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _GuideCard(
                          title: '调节人像景深',
                          steps: [
                            '1、下拉控制中心，点击绿色条最右边的箭头按钮，点开之后就能找到【视频效果】。',
                            '2、左右拖动调整景深,拖动调整灯。',
                          ],
                          imageAsset: 'assets/home/wechat_guide_portrait.png',
                        ),
                        SizedBox(height: dx(16)),
                        const _GuideCard(
                          title: '调节摄影室灯光',
                          steps: [
                            '1、选中摄影室灯光，并点击「↓」。',
                            '2、调整适合的灯光强度。',
                          ],
                          imageAsset: 'assets/home/wechat_guide_lighting.png',
                        ),
                        SizedBox(height: dx(16)),
                        const _GuideCard(
                          title: '优化通话语音',
                          steps: ['选择【语音突显】即可。'],
                          imageAsset: 'assets/home/wechat_guide_voice.png',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: dx(24)),
                ],
              ),
            ),
              Positioned(
                top: topInset,
                left: 0,
                child: IconButton(
                  tooltip: '返回',
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  iconSize: 20.w,
                  color: const Color(0xFF3D0042),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.title,
    required this.steps,
    required this.imageAsset,
  });

  final String title;
  final List<String> steps;
  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GuideCardTitle(title: title),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.w, 20.w, 12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < steps.length; index++) ...[
                    if (index > 0) SizedBox(height: 8.w),
                    Text(
                      steps[index],
                      style: TextStyle(
                        fontFamily: 'PingFang SC',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        letterSpacing: 0,
                        color: const Color(0xCC220B0F),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Image.asset(
              imageAsset,
              width: double.infinity,
              fit: BoxFit.fitWidth,
              semanticLabel: '$title操作示意图',
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideCardTitle extends StatelessWidget {
  const _GuideCardTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      // 未提供 Resource Han Rounded CN，先使用项目中已打包的圆体。
      fontFamily: 'AlimamaFangYuanTiVF',
      fontFamilyFallback: const ['PingFang SC'],
      fontSize: 24.sp,
      fontWeight: FontWeight.w900,
      height: 1,
      letterSpacing: 0,
    );

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          child: Image.asset(
            'assets/home/wechat_guide_title_bg.png',
            width: 180.w,
            height: 56.w,
            excludeFromSemantics: true,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 10.w, 12.w, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 5.5.w),
                  child: Stack(
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          title,
                          style: style.copyWith(
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 2.w
                              ..strokeJoin = StrokeJoin.round
                              ..color = Colors.white,
                          ),
                        ),
                      ),
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3D0042), Color(0xFF9E227D)],
                          stops: [0.4633, 0.8993],
                        ).createShader(bounds),
                        child: Text(title, style: style),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 18.w),
                child: Image.asset(
                  'assets/home/wechat_guide_title_sparkles.png',
                  width: 40.w,
                  height: 40.w,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
