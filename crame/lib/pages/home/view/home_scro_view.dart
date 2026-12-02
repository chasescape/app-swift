import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/home/controller/home_controller.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/detector/detector_tool.dart';

class HomeScroView extends GetView<HomeController> {
  HomeScroView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = const [
      Color(0xFFC7D2FE),
      Color(0xFFFFD8E4),
      Color(0xFFCAF0F8),
    ];
    // final List<String> titles = ['模板标题', '模板标题', '模板标题'];
    return Container(
      margin: EdgeInsets.only(left: 16.w),
      child: SizedBox(
        height: 220.h,
        child: Obx(
          () => ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: controller.homeRecords.length,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              final item = controller.homeRecords[index];
              final usedLink = item.useLinkUrl;
              final allRecords = controller.homeRecords.toList();
              return GestureDetector(
                onTap: () {
                  Get.toNamed(
                    RouteName.moduleDetail,
                    arguments: {
                      "moduleIndex": index,
                      "moduleRecords": allRecords,
                    },
                  );
                },
                child: Container(
                  width: 150.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    gradient: LinearGradient(
                      colors: [colors[index % colors.length], Colors.white],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: DetectorTool(
                            widgetWillAppearCallBack: () {
                              TraceProcess.temShowListTrace(item, "推荐");
                            },
                            child: AICacheImage(
                              cachedImageUrl: usedLink,
                              fit: BoxFit.cover,
                              imageLoadingPlaceholder: (context, url) {
                                return Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14.r),
                                    gradient: LinearGradient(
                                      colors: [
                                        colors[index % colors.length],
                                        Colors.white,
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
