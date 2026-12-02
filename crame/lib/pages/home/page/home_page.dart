import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/home/controller/home_controller.dart';
import 'package:ttfluttersdk/pages/home/view/home_scro_view.dart';
import 'package:ttfluttersdk/pages/home/view/home_seciton_view.dart';
import 'package:ttfluttersdk/pages/home/view/home_top_view.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

/// 首页视图
///
/// 使用 MVVM 架构模式，通过 GetView 绑定 HomeController
/// 页面结构：
/// 1. 顶部横幅轮播图
/// 2. 功能分区视图
/// 3. 推荐标题
/// 4. 推荐内容滚动视图
class HomePage extends GetView<HomeController> {
  HomePage({super.key});

  HomeController controller = Get.put(HomeController());

  /// 构建页面主体
  ///
  /// 返回一个可滚动的单列布局，包含：
  /// - 顶部横幅视图（HomeTopBannerView）
  /// - 功能分区视图（HomeSecitonView）
  /// - 推荐标题
  /// - 推荐内容滚动视图（HomeScroView）
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 页面背景色
      backgroundColor: Colors.white,
      body: SafeArea(
        // 顶部不设置安全区域，让内容可以延伸到状态栏下方
        top: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 顶部横幅轮播图
                    HomeTopBannerView(controller: controller),
                    const _WechatGuideBreathEntry(),
                    SizedBox(height: 16.w),
                    _buildMainActions(),
                    SizedBox(height: 16.h),

                    // 功能分区视图
                    HomeSecitonView(),

                    // 推荐标题
                    _buildRecommendTitle(),
                    SizedBox(height: 12.h),

                    // 推荐内容滚动视图
                    HomeScroView(),
                  ],
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  // controller.loadBannerList();
                  // controller.loadAnyData();
                  SubTool.toPayPage(SubTransModel(fromPostion: '会员icon'));
                },
                child: Container(
                  child: Image.asset(
                    'assets/home/ho_vip.png',
                    width: 78,
                    height: 36,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.aiFaceClick,
              child: Image.asset('assets/images/h_btn1.png'),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: GestureDetector(
              onTap: controller.phtotoControlCLick,
              child: Image.asset('assets/images/h_btn2.png'),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建推荐标题
  ///
  /// 返回一个带左右内边距的文本组件
  /// - 字体大小：16sp
  /// - 字体粗细：700（加粗）
  /// - 文字颜色：#403838
  Widget _buildRecommendTitle() {
    return Obx(
      () => Padding(
        // 左右间距16（符合项目规范）
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Text(
          controller.name.value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF403838),
          ),
        ),
      ),
    );
  }
}

/// 微信视频美颜入口，持续呼吸缩放，方便注意到并可点击。
class _WechatGuideBreathEntry extends StatefulWidget {
  const _WechatGuideBreathEntry();

  @override
  State<_WechatGuideBreathEntry> createState() => _WechatGuideBreathEntryState();
}

class _WechatGuideBreathEntryState extends State<_WechatGuideBreathEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 1, end: 1.06).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: ScaleTransition(
        scale: _scale,
        child: Material(
          color: const Color(0x12FF728E),
          borderRadius: BorderRadius.circular(20.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(20.r),
            onTap: () async {
              TraceProcess.wechatBeautyAction(1);
              if (!mlIsVip) {
                TraceProcess.wechatBeautyAction(2);
                await SubTool.toSubPage(
                  SubTransModel(fromPostion: '微信视频美颜'),
                );
                if (!mlIsVip) return;
              }
              TraceProcess.wechatBeautyAction(3);
              Get.toNamed(RouteName.wechatBeautyGuide);
            },
            child: SizedBox(
              height: 56.w,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Row(
                  children: [
                    const Icon(
                      Icons.video_call_rounded,
                      color: Color(0xFFFF6B91),
                      size: 24,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '微信视频美颜',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF403838),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '查看教程',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF8B7D82),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF8B7D82),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
