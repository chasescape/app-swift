import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';
import '../../mine/tool/web_tool.dart';

class DialogTool {
  static Future<bool> showCheckDialog() async {
    return await Get.dialog(
          CheckDialogWidget(),
          barrierColor: Colors.black.withOpacity(0.75),
          useSafeArea: false,
          barrierDismissible: false,
        ) ??
        false;
  }
}

class CheckDialogWidget extends StatelessWidget {
  const CheckDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(left: 0, right: 0, bottom: 0, child: contenWidget()),
      ],
    );
  }

  Container contenWidget() {
    return Container(
      padding: EdgeInsets.only(bottom: getBottomPadding(), left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 24.h),
          // 标题栏
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: 20.w),
              Text(
                '订阅须知',
                style: TextStyle(
                  fontSize: 17.sp,
                  color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Get.back(result: false);
                },
                child: Container(
                  margin: EdgeInsets.only(right: 0),
                  child: Image.asset(
                    'assets/home/ho_close.png',
                    width: 26.w,
                    height: 26.w,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // 协议文本
          Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 14.sp,
                color: ColorExten.fromHex('#220B0F').withOpacity(0.6),
                height: 1.5,
              ),
              children: [
                TextSpan(text: '我已阅读并同意'),
                TextSpan(
                  text: '《付费会员服务协议》',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      WebTool.tomember();
                    },
                ),
                TextSpan(text: '和'),
                TextSpan(
                  text: '《自动续期服务协议》',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      WebTool.toAuto();
                    },
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 24.h),

          // 同意并继续按钮
          GestureDetector(
            onTap: () {
              Get.back(result: true);
            },
            child: Container(
              width: double.infinity,
              height: 56.h,
              decoration: BoxDecoration(
                color: ColorExten.fromHex('#FF728E'),
                borderRadius: BorderRadius.circular(12.r),
              ),
              alignment: Alignment.center,
              child: Text(
                '同意并继续',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
