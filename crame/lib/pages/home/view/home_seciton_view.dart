import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/home/controller/home_controller.dart';

class HomeSecitonView extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 16, right: 16),
      child: Column(
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (TapDownDetails details) {
                  // details.localPosition 是相对于GestureDetector子widget的坐标
                  // 判断点击位置是在左边还是右边
                  if (details.localPosition.dx < constraints.maxWidth / 2) {
                    // 点击了左边
                    controller.onPhotoLeftClick();
                  } else {
                    // 点击了右边
                    controller.onPhotoRightClick();
                  }
                },
                child: Container(child: Image.asset('assets/home/ho_photot.png')),
              );
            },
          ),

          SizedBox(height: 16.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.filterItemClick();
                  },
                  child: Image.asset('assets/home/ho_0.png'),
                ),
              ),

              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.hightSiluetteClick();
                  },
                  child: Image.asset('assets/home/ho_1.png'),
                ),
              ),

              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.koutuClick();
                  },
                  child: Image.asset('assets/home/ho_2.png'),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.eraseAiAction();
                  },
                  child: Image.asset('assets/home/ho_3.png'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
