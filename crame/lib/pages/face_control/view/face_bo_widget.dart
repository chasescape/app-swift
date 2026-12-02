import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class FaceBoWidget extends GetView<FaceControPageController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 8.h,),
          // 顶部切换按钮
          _buildModeSwitch(),
          // 底部功能列表
          _buildFunctionList(),
        ],
      ),
    );
  }

  /// 构建模式切换按钮
  Widget _buildModeSwitch() {
    return Obx(() => Container(
          decoration: BoxDecoration(
            color: ColorExten.fromHex('#F7F8F9'),
            // color: Colors.yellow,
            borderRadius: BorderRadius.circular(16.r),
          ),
          // padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildModeButton(
                '美颜',
                BeautyMode.beauty,
                controller.currentMode.value == BeautyMode.beauty,
              ),
              SizedBox(width: 0.w),
              _buildModeButton(
                '调节',
                BeautyMode.adjust,
                controller.currentMode.value == BeautyMode.adjust,
              ),
            ],
          ),
        ));
  }

  /// 构建单个模式按钮
  Widget _buildModeButton(String title, BeautyMode mode, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.switchMode(mode),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFFFF6B9D)
                : const Color(0xFF999999),
            fontSize: 16.sp,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  /// 构建功能列表
  Widget _buildFunctionList() {
    return Container(
      height: 70.h,
      margin: EdgeInsets.only(bottom: 34.h),
      // color: Colors.red,
      child: PageView(
        controller: controller.pageController,
        onPageChanged: (index) {
          controller.currentMode.value =
              index == 0 ? BeautyMode.beauty : BeautyMode.adjust;
        },
        children: [
          _buildBeautyList(),
          _buildAdjustList(),
        ],
      ),
    );
  }

  /// 构建美颜功能列表
  Widget _buildBeautyList() {
    final beautyItems = [
      'c_m_0',
      'c_m_1',
      'c_m_2',
      'c_m_3',
      'c_m_4',
    ];

    return _buildItemList(beautyItems);
  }

  /// 构建调节功能列表
  Widget _buildAdjustList() {
    final adjustItems = [
      'c_s_0',
      'c_s_1',
      'c_s_2',
      'c_s_3',
      'c_s_4',
    ];

    return _buildItemList(adjustItems);
  }

  /// 构建通用功能项列表
  Widget _buildItemList(List<String> items) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final icon = entry.value;
          return Expanded(
            child: _buildFunctionItem('assets/control/$icon.png', index),
          );
        }).toList(),
      ),
    );
  }

  /// 构建单个功能项
  Widget _buildFunctionItem(String iconPath, int index) {
    return GestureDetector(
      onTap: () {
        // TODO: 处理功能项点击
        print('点击了: $iconPath');

        controller.clickBeautyItem(index);
      },
      child: Container(
        // width: 50.w,
        // height: 50.w,
        child: Image.asset(
          iconPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}