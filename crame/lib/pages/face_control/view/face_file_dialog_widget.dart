import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/model/beatuty_enum.dart';
import 'package:ttfluttersdk/pages/face_control/view/controller/face_file_dialog_controller.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class FaceFileDialogWidget extends GetView<FaceFileDialogWidgetController> {
  final FaceFileDialogWidgetController controller;

  final FilterSelectType filterSelectType;

  FaceFileDialogWidget({Key? key, required this.filterSelectType})
      : controller = Get.put(FaceFileDialogWidgetController(filterSelectType: filterSelectType)),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Column(
        children: [
          // 顶部按钮栏
          Spacer(),
           _buildTopBar(),

          // 滤镜列表
          _buildFilterList(),
        ],
      ),
    );
  }

  /// 构建顶部按钮栏
  Widget _buildTopBar() {
    return Container(
      height: 56,
      color: Colors.white,
      alignment: Alignment.center,
      padding: EdgeInsets.only(left: 8, right: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 返回按钮
          GestureDetector(
            onTap: controller.cancel,
            child: Image.asset(
              'assets/control/c_bo_back.png',
              width: 40,
              height: 40,
            ),
          ),
          // 标题
          Text(
            controller.filterSelectType.name,
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
          // 确认按钮
          GestureDetector(
            onTap: controller.confirm,
            child: Image.asset(
              'assets/control/c_bo_gou.png',
              width: 40,
              height: 40,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建滤镜列表
  Widget _buildFilterList() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Obx(() => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
            child: Row(
              children: List.generate(
                controller.dataLength(),
                (index) {
                  if (index > 0) {
                    return Row(
                      children: [
                        SizedBox(width: 18),
                        _buildFilterItem(index),
                      ],
                    );
                  }
                  return _buildFilterItem(index);
                },
              ),
            ),
          )),
    );
  }

  /// 构建单个滤镜项
  Widget _buildFilterItem(int index) {
    final isFirstItem = index == 0;
    // 原图不算在索引中，所以判断选中时需要将 selectedIndex + 1 来和 index 比较
    final isSelected = !isFirstItem && controller.selectedIndex.value == (index - 1);
    
    // 原图不能点击
    if (isFirstItem) {
      return GestureDetector(
        onTap: () {
          controller.originClick();
        },
        child: Container(
          width: 50,
          margin: EdgeInsets.only(bottom: 23),
          // color: Colors.green,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 图片容器
              Container(
                width: double.infinity,
                height: controller.filterSelectType == FilterSelectType.mouthColor ? 50 : 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  // color: Colors.red,
                  border: Border.all(
                    color: Colors.transparent,
                    width: 0,
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.asset(
                      'assets/control/c_bo_place.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              // 文字标签
              Text(
                '原图',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF333333),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return GestureDetector(
      onTap: () => controller.selectFilter(index - 1), // 传入的索引减1，因为原图不算
      child: Container(
        width: 52.w,
        margin: EdgeInsets.only(bottom: 23),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 图片容器
            Obx(() => Container(
              height: controller.filterSelectType == FilterSelectType.mouthColor ? 50 : 64,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                border: isSelected && controller.isOpertionedItem.value
                    ? Border.all(
                        color: const Color(0xFFFF6B9D),
                        width: 2,
                      )
                    : Border.all(
                        color: Colors.transparent,
                        width: 0,
                      ),
              ),
              child: Container(
                padding: EdgeInsets.all(1),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.asset(
                    controller.imageName(index - 1),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            )),
            SizedBox(height: 8.h),
            // 文字标签
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                controller.subTitleName(index - 1),
                style: TextStyle(fontSize: 12.sp, color: const Color(0xFF333333), fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}