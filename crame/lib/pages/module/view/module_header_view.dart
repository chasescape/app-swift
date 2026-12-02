import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/pages/history_record/page/history_record.dart';
import 'package:ttfluttersdk/pages/module/controller/module_controller.dart';

class ModuleHeaderView extends StatelessWidget {
  const ModuleHeaderView({super.key, required this.controller});

  final ModuleController controller;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 390 / 152,
      child: Container(
        padding: EdgeInsets.only(top: 54.w),
        child: Column(
          children: [
            // 标题+记录入口
            Container(
              padding: EdgeInsets.only(left: 24.w, right: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/module/module_title.png',
                    width: 48.w,
                    height: 35.w,
                  ),
                  GestureDetector(
                    onTap: () async {
                      Get.to(() => HistoryRecord());
                    },
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/module/record_icon.png',
                          width: 20.w,
                          height: 20.w,
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 4.w),
                          child: Text(
                            "记录",
                            style: TextStyle(
                              fontSize: 14.w,
                              color: Color.fromRGBO(34, 11, 15, 0.80),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 分类列表
            Obx(
              () => Container(
                height: 40.w,
                margin: EdgeInsets.only(top: 22.w),
                child: ListView.builder(
                  controller: controller.headerScrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.categoryList.length,
                  itemBuilder: (_, i) {
                    final c = controller.categoryList[i];
                    return Obx(
                      () => InkWell(
                        highlightColor: Colors.transparent, // 高亮
                        splashColor: Colors.transparent, // 波纹
                        onTap: () => controller.switchCategory(i),
                        child: Container(
                          key: ValueKey('category_$i'),
                          alignment: Alignment.center,
                          margin: EdgeInsets.only(left: i == 0 ? 16.w : 8.w),
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            gradient:
                                controller.selectedId.value == c.id.toString()
                                ? LinearGradient(
                                    colors: [
                                      HexColor('#FF72BD'),
                                      HexColor('#FF728E'),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null, // 未选中时没有渐变
                            color:
                                controller.selectedId.value != c.id.toString()
                                ? HexColor("#F7F8F9")
                                : null,
                            borderRadius: BorderRadius.circular(16.w),
                          ),
                          child: Text(
                            c.name ?? '',
                            style: TextStyle(
                              fontSize: 14.w,
                              color:
                                  controller.selectedId.value == c.id.toString()
                                  ? Colors.white
                                  : Color.fromRGBO(34, 11, 15, 0.6),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
