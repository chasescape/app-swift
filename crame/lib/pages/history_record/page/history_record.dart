import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/history_record/controller/history_record_controller.dart';
import 'package:ttfluttersdk/route/route_name.dart';

class HistoryRecord extends StatelessWidget {
  final HistoryRecordController controller = Get.put(HistoryRecordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context, controller),
          Expanded(child: _buildScrollImage(controller)),
          Obx(
            () => controller.isEditing.isTrue
                ? _buildFooter(context, controller)
                : SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    HistoryRecordController controller,
  ) {
    return AspectRatio(
      aspectRatio: 390 / 92,
      child: Container(
        color: HexColor('#ffffff'),
        padding: EdgeInsets.only(top: 44.w, left: 16.w, right: 16.w),
        child: Stack(
          children: [
            // 返回按钮
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  'assets/module/back_icon.png',
                  width: 40.w,
                  height: 40.w,
                ),
              ),
            ),
            // 标题
            Center(
              child: Text(
                "生成记录",
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            // 编辑/删除按钮
            Align(
              alignment: Alignment.centerRight,
              child: Obx(
                () => GestureDetector(
                  onTap: () {
                    controller.toggleEditing();
                  },
                  child: Container(
                    padding: EdgeInsets.only(
                      top: 10.w,
                      left: 20.w,
                      bottom: 10.w,
                    ), // 增加可点击区域
                    color: Color.fromRGBO(0, 0, 0, 0),
                    child: Text(
                      controller.isEditing.isTrue ? "完成" : "编辑",
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: HexColor("#FF728E"),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollImage(HistoryRecordController controller) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo is ScrollEndNotification) {
          if (!controller.isLoading.value &&
              controller.hasMore.value &&
              scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 50) {
            controller.loadMore();
          }
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => controller.loadFirstPage(),
        child: Obx(() {
          if (controller.historyRecord.isEmpty && !controller.isLoading.value) {
            return const Center(child: Text('暂无记录'));
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(16.w),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 175 / 311,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = controller.historyRecord[index];
                    return Obx(() {
                      var isSelected =
                          (controller.selectedItems.indexWhere(
                            (selectedItem) =>
                                selectedItem['requestId'] == item['requestId'],
                          )) !=
                          -1;
                      return GestureDetector(
                        onTap: () {
                          if (controller.isEditing.value) {
                            controller.toggleSelection(item);
                          } else {
                            Get.toNamed(
                              RouteName.mergeResult,
                              arguments: {
                                "mergeResultUrl":
                                    item["picComps"][0]['url'] ?? "",
                              },
                            );
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12.w),
                          ),
                          child: Stack(
                            children: [
                              if (item["status"] == 1) // 生成中
                                _buildGeneratingState(item)
                              else if (item["status"] == 2) // 已完成
                                _buildCompletedState(item)
                              else // 制作失败
                                _buildFailedState(item),
                              if (controller.isEditing.isTrue)
                                Positioned(
                                  top: 8.w,
                                  right: 8.w,
                                  child: isSelected
                                      ? Container(
                                          width: 20.w,
                                          height: 20.w,
                                          decoration: BoxDecoration(
                                            color: HexColor("#FF728E"), // 粉色背景
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.check,
                                            color: Colors.white, // 白色勾
                                            size: 16.w, // 调整图标大小
                                          ),
                                        )
                                      : Icon(
                                          Icons.circle_outlined,
                                          color: HexColor("#ffffff"), // 粉色图标
                                          size: 24.w,
                                        ),
                                ),
                            ],
                          ),
                        ),
                      );
                    });
                  }, childCount: controller.historyRecord.length),
                ),
              ),
              if (!controller.hasMore.value)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.w),
                    child: Center(
                      child: Text(
                        '已经到底啦~',
                        style: TextStyle(color: Colors.grey, fontSize: 14.w),
                      ),
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildGeneratingState(dynamic item) {
    return GestureDetector(
      onTap: () {
        EasyLoading.showInfo('合成中，请耐心等待～');
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.w),
            child: AICacheImage(
              cachedImageUrl: item['sourceType'] != 'IMG_UPSCALE' ? item['templateUrl'] : item['picSource'][0],
              fit: BoxFit.cover,
              imageLoadingPlaceholder: (context, url) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    gradient: LinearGradient(
                      colors: [Colors.grey, Colors.white],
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
          // 黑色透明模糊遮罩
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), // 模糊效果
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5), // 黑色透明背景
                  borderRadius: BorderRadius.circular(12.w),
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 28.w,
                  height: 28.w,
                  child: CircularProgressIndicator(
                    color: HexColor('#ffffff'),
                    strokeWidth: 3.w,
                  ),
                ),
                SizedBox(height: 8.w),
                Text(
                  "生成中",
                  style: TextStyle(
                    fontSize: 14.w,
                    color: HexColor('#ffffff'),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.w),
                Text(
                  "努力合成中，请耐心等待～",
                  style: TextStyle(
                    fontSize: 14.w,
                    color: Color.fromRGBO(255, 255, 255, 0.80),
                  ),
                ),
              ],
            ),
          ),

          // 渐变遮罩
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 50.w, // 渐变遮罩的高度，根据需要调整
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    HexColor('#220B0F'), // 渐变起始颜色
                    Color.fromRGBO(34, 11, 15, 0), // 渐变结束颜色
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12.w), // 与容器的圆角一致
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12.w,
            left: 12.w,
            right: 12.w,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item['templateName'] ?? '',
                    style: TextStyle(
                      fontSize: 12.w,
                      color: HexColor('#ffffff'),
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  item['compsDate'] != null
                      ? item['compsDate'].replaceAll("/", ".")
                      : '',
                  style: TextStyle(fontSize: 12.w, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedState(dynamic item) {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.w),
            child: AICacheImage(
              cachedImageUrl: controller.getMp4Url(item['picComps'][0]['url']),
              fit: BoxFit.cover,
              imageLoadingPlaceholder: (context, url) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    gradient: LinearGradient(
                      colors: [Colors.grey, Colors.white],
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
        // 渐变遮罩
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 50.w, // 渐变遮罩的高度，根据需要调整
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  HexColor('#220B0F'), // 渐变起始颜色
                  Color.fromRGBO(34, 11, 15, 0), // 渐变结束颜色
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(12.w), // 与容器的圆角一致
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 12.w,
          left: 12.w,
          right: 12.w,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item['templateName'] ?? '',
                  style: TextStyle(
                    fontSize: 12.w,
                    color: HexColor('#ffffff'),
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                item['compsDate'].replaceAll("/", ".") ?? '',
                style: TextStyle(fontSize: 12.w, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFailedState(dynamic item) {
    return GestureDetector(
      onTap: () {
        EasyLoading.showInfo('合成失败，请重新合成！');
      },
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: HexColor("#F7F8F9"),
              borderRadius: BorderRadius.circular(12.w),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/module/cry_icon.png',
                    width: 48.w,
                    height: 48.w,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    "制作失败",
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Color.fromRGBO(34, 11, 15, 0.80),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 渐变遮罩
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 50.w, // 渐变遮罩的高度，根据需要调整
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    HexColor('#220B0F'), // 渐变起始颜色
                    Color.fromRGBO(34, 11, 15, 0), // 渐变结束颜色
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12.w), // 与容器的圆角一致
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12.w,
            left: 12.w,
            right: 12.w,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item['templateName'] ?? '',
                    style: TextStyle(
                      fontSize: 12.w,
                      color: HexColor('#ffffff'),
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  item['compsDate'] != null
                      ? item['compsDate'].replaceAll("/", ".")
                      : '',
                  style: TextStyle(fontSize: 12.w, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(
    BuildContext context,
    HistoryRecordController controller,
  ) {
    return Container(
      height: 110.w,
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: HexColor("#FF5A5A"),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.w),
              ),
              fixedSize: Size(358.w, 56.w),
            ),
            onPressed: () {
              // 删除操作逻辑
              if (controller.selectedItems.isEmpty) {
                EasyLoading.showInfo('请选择要删除的记录～');
                return;
              }
              Get.defaultDialog(
                title: "确认删除此记录？",
                titlePadding: EdgeInsets.only(top: 24.w),
                titleStyle: TextStyle(
                  fontSize: 17.w,
                  color: Color.fromRGBO(34, 11, 15, 0.8),
                  fontWeight: FontWeight.w600,
                ),
                radius: 20.w,
                backgroundColor: HexColor('#ffffff'),
                contentPadding: EdgeInsets.only(left: 16.w, right: 16.w),
                content: Container(
                  width: 276.w,
                  margin: EdgeInsets.only(top: 10.w),
                  child: Column(
                    children: [
                      Text(
                        "删除后不可恢复哦～",
                        style: TextStyle(
                          fontSize: 14.w,
                          color: Color.fromRGBO(34, 11, 15, 0.4),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Get.back();
                              },
                              child: Container(
                                width: 133.w,
                                height: 54.w,
                                decoration: BoxDecoration(
                                  color: HexColor('#F7F8F9'),
                                  borderRadius: BorderRadius.circular(16.w),
                                ),
                                child: Center(
                                  child: Text(
                                    '再想想',
                                    style: TextStyle(
                                      fontSize: 16.w,
                                      color: Color.fromRGBO(34, 11, 15, 0.8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                // 执行删除逻辑
                                Get.back();
                                controller.delRecord();
                              },
                              child: Container(
                                width: 133.w,
                                height: 54.w,
                                decoration: BoxDecoration(
                                  color: HexColor('#FF5A5A'),
                                  borderRadius: BorderRadius.circular(16.w),
                                ),
                                child: Center(
                                  child: Text(
                                    '删除',
                                    style: TextStyle(
                                      fontSize: 16.w,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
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
                cancel: Container(),
                confirm: Container(),
                onConfirm: () {},
                onCancel: () => Get.back(),
              );
            },
            child: Text(
              "删除",
              style: TextStyle(fontSize: 16.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
