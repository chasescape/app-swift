import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/custom_slider.dart';
import 'package:ttfluttersdk/pages/face_control/view/controller/face_slider_dialog_widget_controller.dart';

class FaceSliderDialogWidget extends GetView<FaceSliderDialogWidgetController> {
  final String title;
  final void Function(double value)? onProgressChange;
  final int typeFlag;

  FaceSliderDialogWidget({Key? key, required this.title, this.onProgressChange, required this.typeFlag}) : super(key: key);

  @override
  FaceSliderDialogWidgetController get controller => Get.put(FaceSliderDialogWidgetController(typeFlag: typeFlag));

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 顶部按钮栏
          Spacer(),
          Container(
            width: double.infinity,
            color: Colors.white,
            child: _buildTopBar(),
          ),

          /// 进度Container
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 0),
            color: Colors.white,
            child: Column(
              children: [
                // 百分比显示文本
                Obx(
                  () => Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${controller.progress.value.toInt()}%',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                // 自定义滑块组件
                CustomSlider(
                  initialValue: 0,
                  onChanged: (value) {
                    controller.updateProgress(value);
                    onProgressChange?.call(value);
                  },
                ),
                SizedBox(height: 54),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建顶部按钮栏
  Widget _buildTopBar() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 返回按钮
          // 返回按钮
          GestureDetector(
            onTap: controller.cancel,
            child: Image.asset(
              'assets/control/c_bo_back.png',
              width: 40,
              height: 40,
            ),
          ),
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),),
          // 标题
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
}
