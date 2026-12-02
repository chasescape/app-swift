import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/view/controller/face_play_widget_controller.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class FacePlayWidget extends GetView<FacePlayWidgetController> {
  @override
  FacePlayWidgetController get controller =>
      Get.put(FacePlayWidgetController());

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.transparent,
      child: Column(
        children: <Widget>[
          Spacer(),
          _buildTopBar(),
          Container(
            width: double.infinity,
            height: 48,
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '颜色',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child:  ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.selectColors.length,
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () => controller.toggleSelect(index),
                          child: Obx(
                            () => Container(
                              width: 48,
                              height: 48,
                              margin: EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                border: controller.selectIndex.value == index && controller.isBeignSelected.value
                                    ? Border.all(
                                        color: ColorExten.fromHex('#FF728E'),
                                        width: 2,
                                      )
                                    : Border.all(
                                        color: Colors.transparent,
                                        width: 0,
                                      ),
                                borderRadius: BorderRadius.circular(4),
                                color: ColorExten.fromHex(
                                  controller.selectColors[index],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 40),
        ],
      ),
    );
  }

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
          Text(
            '美妆',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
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
