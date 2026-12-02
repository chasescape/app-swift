import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/tab_main/controller/tab_main_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ttfluttersdk/common_widget/privacy_dialog.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

class TabMainPage extends GetView<TabMainController> {
  const TabMainPage({super.key});

  Color _itemColor(bool selected) =>
      selected ? const Color(0xFFFF4F9A) : const Color(0xFF8A7D7D);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final bottomPadding = MediaQuery.of(context).padding.bottom;
        // 底部导航栏高度：49 + 底部安全区域
        final bottomBarHeight = 49.0 + bottomPadding;
        // 按钮距离底部导航栏的距离
        const buttonOffset = 90.0;
        
        return Scaffold(
          body: Stack(
            children: [
              PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                physics: const NeverScrollableScrollPhysics(), // 禁止手势滑动
                children: [
                  controller.getTab(0), // 照片
                  controller.getTab(1), // 模板
                  controller.getTab(2), // 我的
                ],
              ),
              // 说明按钮 - 右边偏下位置
              Positioned(
                right: 0,
                bottom: 70,
                child: _buildPrivacyButton(context),
              ),
            ],
          ),
          bottomNavigationBar: _buildCustomBottomTabBar(),
        );
      },
    );
  }

  /// 自定义底部导航栏
  Widget _buildCustomBottomTabBar() {
    final bottomPadding = MediaQuery.of(Get.context!).padding.bottom;
    // iOS标准TabBar高度：49pt
    const double baseHeight = 49.0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tab内容区域，固定高度49pt，内容在此区域内居中
          SizedBox(
            height: baseHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            _buildTabItem(
              index: 0,
              label: '照片',
              iconPath: 'assets/images/tab_1_un.png',
              selectedIconPath: 'assets/images/tab_1.png',
            ),
            _buildTabItem(
              index: 1,
              label: '模板',
              iconPath: 'assets/images/tab_2_un.png',
              selectedIconPath: 'assets/images/tab_2.png',
            ),
            _buildTabItem(
              index: 2,
              label: '我的',
              iconPath: 'assets/images/tab_3_un.png',
              selectedIconPath: 'assets/images/tab_3.png',
            ),
          ],
          ),
        ),
          // 底部安全区域填充（刘海屏有值，非刘海屏为0）
          SizedBox(height: bottomPadding),
        ],
      ),
    );
  }

  /// 构建单个 Tab 项
  Widget _buildTabItem({
    required int index,
    required String label,
    required String iconPath,
    required String selectedIconPath,
  }) {
    final isSelected = controller.currentIndex.value == index;
    
    return GestureDetector(
      onTap: () => controller.switchTab(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              isSelected ? selectedIconPath : iconPath,
              width: 24,
              height: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: _itemColor(isSelected),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                height: 1.0, // 设置行高为1.0，减少文字高度
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 构建隐私说明按钮
  Widget _buildPrivacyButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        PrivacyDialog.show(context);
      },
      child: Visibility(
        visible: mlIsReView,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline,
                size: 16.sp,
                color: const Color(0xFF666666),
              ),
              SizedBox(width: 6.w),
              Text(
                '说明',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF666666),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
