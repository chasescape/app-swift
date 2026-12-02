import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/pages/login_page/controller/login_page_controller.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';

class LoginPage extends StatelessWidget {
  final controller = Get.find<LoginPageController>(); // ← 取控制器
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 背景图
          Container(
            width: double.infinity,
            height: 251.w,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/module/phone_bg.png'), // 背景图路径
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 主体内容
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 22.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 63.w),
                  GestureDetector(
                    onTap: () {
                      Get.back(result: 'back_icon');
                      BluTool.track('app_activity', {
                        'activity_name': '手机号绑定',
                        'activity_state': '返回关闭页面',
                      });
                    },
                    child: Image.asset(
                      'assets/module/back_icon.png',
                      width: 32.w,
                      height: 32.w,
                    ),
                  ),
                  SizedBox(height: 16.w),
                  Text(
                    '手机号登录',
                    style: TextStyle(
                      fontSize: 24.w,
                      color: Color.fromRGBO(34, 11, 15, 0.8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 44.w),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: Color.fromRGBO(0, 0, 0, 0.1),
                        width: 1.w,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 12.w,
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/module/phone_icon.png',
                            width: 24.w,
                            height: 24.w,
                          ),
                          Container(
                            width: 0.5.w,
                            height: 17.w,
                            margin: EdgeInsets.only(left: 20.w, right: 20.w),
                            color: Color.fromRGBO(0, 0, 0, 0.1),
                          ),
                          Expanded(
                            child: TextField(
                              controller: controller.phoneController,
                              decoration: InputDecoration(
                                hintText: '请输入手机号',
                                hintStyle: TextStyle(
                                  color: Color.fromRGBO(0, 0, 0, 0.4),
                                ),
                                border: InputBorder.none,
                              ),
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(
                                  11,
                                ), // 限制手机号长度为11位
                                FilteringTextInputFormatter
                                    .digitsOnly, // 限制只能输入数字
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: Color.fromRGBO(0, 0, 0, 0.1),
                        width: 1.w,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 12.w,
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/module/info_icon.png',
                            width: 24.w,
                            height: 24.w,
                          ),
                          Container(
                            width: 0.5.w,
                            height: 17.w,
                            margin: EdgeInsets.only(left: 20.w, right: 20.w),
                            color: Color.fromRGBO(0, 0, 0, 0.1),
                          ),
                          Expanded(
                            child: TextField(
                              controller: controller.verifyController,
                              decoration: InputDecoration(
                                hintText: '请输入验证码',
                                hintStyle: TextStyle(
                                  color: Color.fromRGBO(0, 0, 0, 0.4),
                                ),
                                border: InputBorder.none,
                              ),
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(
                                  6,
                                ), // 限制验证码长度为6位
                                FilteringTextInputFormatter
                                    .digitsOnly, // 限制只能输入数字
                              ],
                            ),
                          ),
                          Obx(() {
                            final text = controller.codeText.value;
                            if (text == '...') {
                              // loading
                              return SizedBox(
                                width: 16.w,
                                height: 16.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.w,
                                ),
                              );
                            }

                            // 倒计时/默认文案
                            final blueStyle = TextStyle(
                              fontSize: 14.w,
                              color: Colors.blue,
                            );
                            final grayStyle = TextStyle(
                              fontSize: 14.w,
                              color: HexColor('#FF728E'),
                            );

                            TextSpan span;
                            if (controller.codeRunning.value &&
                                text.contains('秒')) {
                              final match = RegExp(r'(\d+)秒').firstMatch(text)!;
                              final sec = match.group(1)!;
                              final prefix = text.substring(0, match.start);
                              // final suffix = text.substring(match.end);
                              span = TextSpan(
                                children: [
                                  TextSpan(text: prefix, style: grayStyle),
                                  TextSpan(text: sec, style: blueStyle),
                                  TextSpan(text: '秒后可重新获取', style: grayStyle),
                                ],
                              );
                            } else {
                              span = TextSpan(text: text, style: grayStyle);
                            }
                            return GestureDetector(
                              onTap: () {
                                if (controller.codeRunning.value) return;
                                // 获取验证码逻辑
                                controller.getVerificationCode();
                                BluTool.track('app_activity', {
                                  'activity_name': '手机号绑定',
                                  'activity_state': '获取验证码',
                                });
                              },
                              child: RichText(text: span),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 42.w),
                  ElevatedButton(
                    onPressed: () async {
                      BluTool.track('app_activity', {
                        'activity_name': '手机号绑定',
                        'activity_state': '登录',
                      });
                      // 登录逻辑
                      var res = await controller.login();
                      if (res == 0) return;
                      if (res != null && res['token'] != null) {
                        Get.back(result: 'is_bind');
                      } else {
                        EasyLoading.showInfo('验证码错误！');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HexColor('#FF728E'),
                      minimumSize: Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          16.w,
                        ), // 设置圆角大小为12.w
                      ),
                    ),
                    child: Text(
                      '立即登录',
                      style: TextStyle(
                        fontSize: 16.w,
                        color: HexColor('#ffffff'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
