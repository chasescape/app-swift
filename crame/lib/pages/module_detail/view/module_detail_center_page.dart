import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/module_detail/controller/module_detail_controller.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';
import 'package:video_player/video_player.dart';

/// 单个分类的页面，独立管理数据
class ModuleDetailCenterPage extends StatefulWidget {
  final int currentModuleIndex;

  const ModuleDetailCenterPage({super.key, required this.currentModuleIndex});

  @override
  State<ModuleDetailCenterPage> createState() => _ModuleDetailCenterPageState();
}

class _ModuleDetailCenterPageState extends State<ModuleDetailCenterPage>
    with RouteAware, AutomaticKeepAliveClientMixin {
  final controller = Get.find<ModuleDetailController>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // 初始化时加载数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadRecordByIdx(widget.currentModuleIndex);
    });
  }

  /// 判断当前页面是否为视频模板（基于自身数据，而非全局 isVideo）
  bool get _isVideoPage => controller.isVideoAtIndex(widget.currentModuleIndex);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Obx(() {
          if (controller.itemListArray.isEmpty ||
              widget.currentModuleIndex >= controller.itemListArray.length ||
              controller.itemListArray[widget.currentModuleIndex].isEmpty) {
            return Container();
          }

          final pageIsVideo = _isVideoPage;

          // 如果是图片模板
          if (!pageIsVideo) {
            // 安全校验 selectedPicIndex
            final picIdx = controller.selectedPicIndex.value;
            final itemLen = controller.itemListArray[widget.currentModuleIndex].length;
            // 只有当前活跃页才使用 selectedPicIndex，其他页显示第一张
            final isActivePage = widget.currentModuleIndex == controller.currentModuleIndex.value;
            final safeIdx = isActivePage ? (picIdx < itemLen ? picIdx : 0) : 0;

            return Positioned.fill(
              child: AICacheImage(
                cachedImageUrl: controller
                    .itemListArray[widget.currentModuleIndex][safeIdx]
                    .templateLink,
                fit: BoxFit.cover,
                imageLoadingPlaceholder: (context, url) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.w),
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
            );
          }

          // 视频模板：检查该页是否有对应的视频控制器
          final vc = controller.videoControllerMap[widget.currentModuleIndex];
          if (vc == null || !vc.value.isInitialized) {
            // 视频还在加载中，显示占位
            return Positioned.fill(
              child: Container(
                color: HexColor('#999999'),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            );
          }

          // 使用视频实际宽高比，cover 填满区域，避免 1:1 等比例视频变形
          final aspectRatio = vc.value.aspectRatio > 0
              ? vc.value.aspectRatio
              : (9 / 16);
          return Positioned.fill(
            child: Container(
              color: HexColor('#999999'),
              child: FittedBox(
                fit: BoxFit.cover,
                alignment: Alignment.center,
                child: SizedBox(
                  width: 100 * aspectRatio,
                  height: 100,
                  child: VideoPlayer(
                    vc,
                    key: ValueKey('video_${widget.currentModuleIndex}'),
                  ),
                ),
              ),
            ),
          );
        }),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Obx(() {
            if (widget.currentModuleIndex >= controller.itemListArray.length) {
              return const SizedBox.shrink();
            }
            return controller
                        .itemListArray[widget.currentModuleIndex]
                        .isEmpty ||
                    controller
                        .itemListArray[widget.currentModuleIndex]
                        .first
                        .templateLink
                        .contains('.mp4')
                ? const SizedBox.shrink()
                : _BottomImageList();
          }),
        ),
      ],
    );
  }

  /* 底图列表（横向滚动 + 选中边框 + 勾选） */
  Widget _BottomImageList() {
    return Container(
      height: 83.w,
      padding: EdgeInsets.only(left: 16.w, right: 16.w),
      margin: EdgeInsets.only(bottom: 30.w),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.itemListArray[widget.currentModuleIndex].length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          return Obx(() {
            return InkWell(
              onTap: () {
                controller.selectedPicIndex.value = i;
                BluTool.track('app_activity', {
                  'activity_name': '素材详情页展示',
                  'activity_state': '左右滑动',
                  'object_string1': controller
                      .recordList[widget.currentModuleIndex]
                      .templateName,
                  'object_string2': controller
                      .recordList[widget.currentModuleIndex]
                      .templateId.toString(),
                  'object_string3':
                      controller
                              .recordList[widget.currentModuleIndex]
                              .sourceType ==
                          'ImageFaceSwap'
                      ? '图片'
                      : '视频',
                  'object_string4':
                      controller.recordList[widget.currentModuleIndex].itemId.toString(),
                  'object_string5':
                      controller.recordList[widget.currentModuleIndex].mainId.toString(),
                });
              },
              child: Stack(
                children: [
                  Container(
                    width: 65.w,
                    height: 83.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: controller.selectedPicIndex.value == i
                            ? HexColor('#FF728E')
                            : Colors.transparent,
                        width: 2.w,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.w),
                      child: AICacheImage(
                        cachedImageUrl: controller
                            .itemListArray[widget.currentModuleIndex][i]
                            .templateLink,
                        width: 65.w,
                        height: 83.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (controller.selectedPicIndex.value == i)
                    Positioned(
                      right: 6.w,
                      bottom: 6.w,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: HexColor('#FF728E'),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 14.w,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            );
          });
        },
      ),
    );
  }
}
