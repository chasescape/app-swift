import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/mine/controller/mine_person_page_controller.dart';
import 'package:ttfluttersdk/util/msg/msg.dart';

class MinePersonPage extends GetView<MinePersonPageController> {
  MinePersonPageController controller = Get.put(MinePersonPageController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,

            /// 浅灰色背景
            color: Color(0xFFF9F4F9),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Image.asset('assets/my/m_back.png', fit: BoxFit.cover),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              bottom: true,
              child: Container(
                margin: EdgeInsets.only(
                  top: 44,
                  left: 16,
                  right: 16,
                  bottom: 12,
                ),
                child: SingleChildScrollView(
                  controller: controller.scrollController,
                  child: Column(children: [ContentMyWidget()]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContentMyWidget extends StatelessWidget {
  const ContentMyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final MinePersonPageController controller = Get.find();
    return Container(
      width: double.infinity,
      child: Column(
        children: [
          /// 我的
          GestureDetector(
            onTap: () {
              MinePersonPageController ctx = Get.find();
              ctx.onTestPage();
            },
            child: Container(
              margin: EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  Image.asset('assets/my/m_my.png', width: 48, height: 35),
                  Spacer(),
                ],
              ),
            ),
          ),

          GestureDetector(
            onTap: () {
              controller.onTestPage();
            },
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                image: DecorationImage(
                  image: AssetImage('assets/my/m_logo.png'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          SizedBox(height: 12.h),

          Text(
            '魅力相机',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),

          Obx(
            () => Text(
              '版本 V${controller.version.value}',
              style: TextStyle(fontSize: 12.sp, color: Color(0xFF999999)),
            ),
          ),

          SizedBox(height: 12.h),

          GestureDetector(
            onTap: () {
              controller.oepnVip();
            },
            child: Container(
              width: double.infinity,

              child: Obx(
                () => AspectRatio(
                  aspectRatio: 716 / 336,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Visibility(
                        visible: !dragClaim().budgeComeshortLauderNapalm.value,
                        child: Image.asset(
                          'assets/my/m_vip.png',
                          width: double.infinity,
                        ),
                      ),

                      Visibility(
                        visible: dragClaim().budgeComeshortLauderNapalm.value,
                        child: Image.asset(
                          'assets/my/m_vip1.png',
                          width: double.infinity,
                        ),
                      ),

                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Visibility(
                          visible: dragClaim().budgeComeshortLauderNapalm.value,
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/my/m_icon_vip.png',
                                width: 20,
                                height: 20,
                              ),
                              SizedBox(width: 4),
                              Text(
                                '会员有效期至：${Msg.getVipDeadLine()}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: controller.minePersonList.length,
              itemBuilder: (BuildContext context, int index) {
                return GestureDetector(
                  onTap: () {
                    controller.onMinePersonItemTap(index);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 64.h,
                    decoration: BoxDecoration(color: Colors.transparent),
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Image.asset(
                          controller.minePersonList[index].imageName,
                          width: 24,
                          height: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          controller.minePersonList[index].title,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black.withOpacity(0.8),
                          ),
                        ),
                        Spacer(),
                        Image.asset(
                          'assets/my/m_arrow.png',
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
