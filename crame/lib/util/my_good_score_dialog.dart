import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../pages/history_record/model/history_record_model.dart';
import '../pages/mine/tool/web_tool.dart';
import 'appi_url.dart';
import 'bridge_tool.dart';
import 'const_calcute.dart';




//评分反馈弹窗
class myGoodScoreDialog extends StatelessWidget {

  const myGoodScoreDialog({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 获取屏幕高度
    final screenHeight = MediaQuery.of(context).size.height;
    // 计算向上偏移的比例：Alignment 的 y 值基于父容器的一半高度
    // 向上移动 32.w，相对于屏幕高度的一半
    final offsetY = -32.w / (screenHeight / 2);
    
    return Dialog(
      backgroundColor: Colors.transparent,
      alignment: Alignment(0, offsetY),
      child: Container(
        width: 308.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          color: HexColor('#FFFFFF'),
        ),
        padding: EdgeInsets.only(top: 30.w,bottom: 16.w),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // 图标
              Image.asset(
                'assets/images/good_score_bg.png',
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
              SizedBox(height: 20.h),





              // 按钮区域
              Container(
                height: 54.w,
                margin: EdgeInsets.only(left: 16.w,right: 16.w),
                child: Row(
                  children: [
                    // 去反馈按钮
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          WebTool.toCustomer();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: HexColor('#F7F8F9'),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Center(
                            child: Text(
                              "不好用",
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: HexColor('#CC220B0F'),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10.w),



                    // 给好评按钮
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          Navigator.of(context).pop();
                          await _myshowInAppReview();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            gradient: LinearGradient(
                              colors: [HexColor('#FF5A5A'), HexColor('#FF5A5A')],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "五星好评",
                              style: TextStyle(
                                fontSize: 18.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              ],
            ),
          ),
      );

  }

  // 显示系统原生评分弹窗
  Future<void> _myshowInAppReview() async {
    try {
      final InAppReview inAppReview = InAppReview.instance;

      // 检查是否支持应用内评分
      if (await inAppReview.isAvailable()) {
        // 显示系统原生评分弹窗
        await inAppReview.requestReview();
      } else {
        // 如果不支持应用内评分，可以显示提示或使用其他方式
        print('应用内评分不可用');
        // 可以在这里添加备用方案，比如跳转到App Store
      }
    } catch (e) {
      print('显示评分弹窗失败: $e');
      // 可以在这里添加错误处理
    }
  }
}

 Future<bool> getGoodScoreConfig() async {
  Map<String, dynamic> params = {
    "data": {'serviceCode': "MARK"},
  };
  final re1 = await BridgeTool().postRequest(AppiUrl.userBehaviorConfig, params);

  final recordData = jsonDecode(re1.backData);
  if (recordData['configs']  != null){
    var map = jsonDecode(recordData['configs']) as Map<String, dynamic>;
    return map['display'];
  }
  return false;
}

// // 在需要显示弹窗的地方调用，info的包名字记得更换
// showHlGoohwcoreScoreDialog(context);
// 显示弹窗的方法
void showmyGoohwcoreScoreDialog(BuildContext context) async {
  //审核模式不出好评弹窗
  if (mlIsReView){
    return;
  }

  //检查是否是显示过一次 显示过就不再显示了
  if (!await myShouldShowGoodScore()){
    return;
  }

  //显示好评弹窗,标记已经显示过了
  await myMarkGoodScoreCompleted();

  //获取好评配置
  final isShow = await getGoodScoreConfig();
  if(!isShow){
    return;
  }


  showDialog(
    context: context,
    barrierDismissible: false, // 设置为false，不允许点击外部关闭
    barrierColor: Colors.black.withOpacity(0.5), // 半透明黑色背景
    builder: (BuildContext context) {
      return GestureDetector(
        onTap: () {
          // 点击弹窗外部区域时关闭弹窗
          Navigator.of(context).pop();
        },
        child: Material(
          type: MaterialType.transparency,
          child: Center(
            child: GestureDetector(
              onTap: () {
                // 点击弹窗内容时不关闭弹窗
                // 这里什么都不做，防止事件冒泡
              },
              child: const myGoodScoreDialog(
              ),
            ),
          ),
        ),
      );
    },
  );
}


/// 检查是否是显示过一次 显示过就不再显示了
Future<bool> myShouldShowGoodScore() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('my_has_completed_good_score') ?? true;
}

/// 检查是否是显示过一次 显示过就不再显示了
Future<void> myMarkGoodScoreCompleted() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('my_has_completed_good_score', false);
}

