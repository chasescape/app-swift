import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/merge_result_page/service/merge_result_page_service.dart';
import 'package:ttfluttersdk/pages/merge_result_page/controller/merge_result_page_controller.dart';
import 'package:ttfluttersdk/pages/module_detail/controller/module_detail_controller.dart';
import 'package:ttfluttersdk/pages/module_detail/model/module_template_detail_model.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';
import 'package:ttfluttersdk/util/imgWaterMask.dart';
import 'package:ttfluttersdk/util/app_route_observer.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_info.dart';
import 'package:ttfluttersdk/util/image_saver.dart';
import 'package:ttfluttersdk/util/videoWaterMask.dart';
import 'package:ttfluttersdk/util/video_saver.dart';
import 'package:video_player/video_player.dart';

class MergeResultPagePage extends StatefulWidget {
  const MergeResultPagePage({super.key});

  @override
  State<MergeResultPagePage> createState() => _MergeResultPagePageState();
}

class _MergeResultPagePageState extends State<MergeResultPagePage>
    with RouteAware {
  // MergeResultPagePage({super.key});
  final controller = Get.find<MergeResultPageController>(); // ← 取控制器
  bool _hasPreparedPage = false;
  bool _hasRequestedMerge = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preparePageDataOnce();
    });
  }

  void _preparePageDataOnce() {
    if (_hasPreparedPage) return;
    _hasPreparedPage = true;

    controller.mergeResultUrl.value = "";
    final args = Get.arguments;
    if (args == null || args is! Map<String, dynamic>) return;

    if (args['mergeResultUrl'] is String && args['mergeResultUrl'].isNotEmpty) {
      controller.mergeResultUrl.value = args['mergeResultUrl'];
      if (controller.mergeResultUrl.value.contains('.mp4')) {
        controller.initVideoPlayer(controller.mergeResultUrl.value);
      }
      return;
    }

    final itemList = args['itemList'] as ItemList;
    final digital = args['digital'];
    final moduleMergeType = args['moduleMergeType'] as ModuleMergeType;
    controller.moduleMergeType = moduleMergeType;

    if (digital is UserPhotoRecordInfo) {
      controller.digital1.value = digital;
    } else if (digital is List<UserPhotoRecordInfo>) {
      controller.digital2.value = digital;
      controller.isMultiple.value = true;
    }

    controller.itemList.value = itemList;
    if (controller.itemList.value.templateLink.contains('.mp4')) {
      controller.initVideoPlayer(controller.itemList.value.templateLink);
    }

    _requestMergeResult();
  }

  void _requestMergeResult() {
    if (_hasRequestedMerge || controller.mergeResultUrl.isNotEmpty) return;
    _hasRequestedMerge = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.isMerging = true;
      var res = await MergeResultPageService().toMergeResult(
        controller.isMultiple.value
            ? controller.digital2
            : controller.digital1.value,
        controller.itemList.value,
        controller.itemList.value.templateLink.contains('.mp4'),
        controller.moduleMergeType,
      );

      BluTool.track('app_activity', {
        'activity_name': '素材使用',
        'activity_state': '点击制作',
        'object_string1': controller.itemList.value.templateName,
        'object_string2': controller.itemList.value.templateId.toString(),
        'object_string3':
            controller.itemList.value.sourceType == 'ImageFaceSwap'
            ? '图片'
            : '视频',
        'object_string4': controller.itemList.value.itemId.toString(),
        'object_string5': controller.itemList.value.mainId.toString(),
      });
      print("合成页拿到的合成链接：$res");
      if (res is String) {
        controller.mergeResultUrl.value = res;
        if (res.contains('.mp4')) {
          controller.initVideoPlayer(res);
        }
      }
    });
  }

  @override
  void didPush() {
    super.didPush();
    if (controller.isHasInitVideo.value) {
      controller.videoController?.play();
    }
  }

  @override
  void didPushNext() {
    super.didPushNext();
    if (controller.isHasInitVideo.value) {
      controller.videoController?.pause();
    }
  }

  @override
  void didPop() {
    super.didPop();
    if (controller.isHasInitVideo.value) {
      controller.videoController?.pause();
    }
  }

  @override
  void dispose() {
    // 检查控制器是否已经被释放
    if (controller.isHasInitVideo.value) {
      controller.videoController?.pause();
      controller.videoController?.dispose();
      controller.isHasInitVideo.value = false;
    }
    AppRouteObserver().routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    /// 路由订阅
    AppRouteObserver().routeObserver.subscribe(
      this,
      ModalRoute.of(context) as PageRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context, controller),
          Expanded(child: _buildBody()),

          Obx(() {
            if (controller.mergeResultUrl.isNotEmpty) {
              return _buildFooter(context);
            }
            return Container();
          }),
        ],
      ),
    );
  }

  /* 顶部标题栏（居中） */
  Widget _buildHeader(
    BuildContext context,
    MergeResultPageController controller,
  ) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 92.w,
      padding: EdgeInsets.only(
        top: 44.w,
        left: 16.w,
        right: 16.w,
        bottom: 20.w,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4.w)],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            child: InkWell(
              onTap: () {
                Get.back();
                if (controller.isMerging) {
                  BluTool.track('app_activity', {
                    'activity_name': '素材使用',
                    'activity_state': '返回首页',
                    'object_string1': controller.itemList.value.templateName,
                    'object_string2': controller.itemList.value.templateId
                        .toString(),
                    'object_string3':
                        controller.itemList.value.sourceType == 'ImageFaceSwap'
                        ? '图片'
                        : '视频',
                    'object_string4': controller.itemList.value.itemId
                        .toString(),
                    'object_string5': controller.itemList.value.mainId
                        .toString(),
                  });
                  controller.isMerging = false;
                }
              },
              child: Image.asset(
                'assets/module/back_icon.png',
                width: 40.w,
                height: 40.w,
              ),
            ),
          ),
          Obx(
            () => Container(
              constraints: BoxConstraints(maxWidth: 230.w),
              child: Text(
                controller.itemList.value.templateName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.w,
                  color: Color.fromRGBO(34, 11, 15, 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 视频按真实宽高比显示，不变形
  /// [useScreenWidth] 为 true 时（结果页）宽度等于屏幕宽度，区域内居中并使用 cover
  Widget _buildCoverVideo(
    VideoPlayerController vc,
    Key key, {
    bool useScreenWidth = false,
  }) {
    final cachedRatio = controller.cachedVideoAspectRatio.value;
    final currentRatio = vc.value.isInitialized && vc.value.aspectRatio > 0
        ? vc.value.aspectRatio
        : 0.0;
    final aspectRatio = cachedRatio > 0
        ? cachedRatio
        : (currentRatio > 0 ? currentRatio : (9 / 16));

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = MediaQuery.of(context).size.width;
        final screenH = MediaQuery.of(context).size.height;
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;

        if (useScreenWidth) {
          // 结果页：宽度屏宽，高度与进度页保持同一比例，避免状态切换后看起来变形
          final availableW = screenW;
          final availableH = (availableW / aspectRatio).clamp(0.0, screenH);

          return SizedBox(
            width: availableW,
            height: availableH,
            child: ClipRect(
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 100 * aspectRatio,
                    height: 100,
                    child: VideoPlayer(vc, key: key),
                  ),
                ),
              ),
            ),
          );
        } else {
          // 进度页：使用约束宽度，cover 填满
          final w = maxW.isFinite && maxW > 0 ? maxW : screenW;
          final h = maxH.isFinite && maxH > 0
              ? maxH
              : (w / aspectRatio).clamp(0.0, screenH);

          return SizedBox(
            width: w,
            height: h,
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,
              child: SizedBox(
                width: 100 * aspectRatio,
                height: 100,
                child: VideoPlayer(vc, key: key),
              ),
            ),
          );
        }
      },
    );
  }

  /// 页面
  Widget _buildBody() {
    return Obx(() {
      return SingleChildScrollView(
        // ← 整体滚动
        child: controller.mergeResultUrl.isEmpty
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 38.w), // 1. 先空出 38 间距
                  // 2. 圆角图片容器（宽 294，高随图）
                  Center(
                    child: Container(
                      width: 294.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24.w),
                        color: Colors.white,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Obx(() {
                        String url = controller.itemList.value.templateLink;
                        bool isVideo = url.contains('.mp4');
                        return ClipRRect(
                          // borderRadius: BorderRadius.circular(16.w),
                          child: !isVideo
                              ? AICacheImage(
                                  cachedImageUrl: url,
                                  fit: BoxFit.cover,
                                  imageLoadingPlaceholder: (context, url) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        // borderRadius: BorderRadius.circular(14.w),
                                        gradient: LinearGradient(
                                          colors: [Colors.grey, Colors.white],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.06,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                )
                              : _buildCoverVideo(
                                  controller.videoController!,
                                  Key(url),
                                ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(height: 20.w),

                  /// 圆进度圈
                  Center(
                    child: SizedBox(
                      width: 84.w,
                      height: 84.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 灰色底环
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: 1,
                              strokeWidth: 4.w,
                              backgroundColor: Colors.transparent,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color.fromRGBO(31, 31, 31, 0.08),
                              ),
                            ),
                          ),
                          // 粉色进度环
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: controller.progress.value,
                              strokeWidth: 6.w,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                HexColor('#FF728E'),
                              ),
                            ),
                          ),
                          // 中间文字
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${(controller.progress.value * 100).floor().clamp(0, 99)}',
                                  style: TextStyle(
                                    fontSize: 32.w, // 数值大
                                    fontWeight: FontWeight.w700,
                                    color: Color.fromRGBO(34, 11, 15, 0.80),
                                  ),
                                ),
                                TextSpan(
                                  text: '%',
                                  style: TextStyle(
                                    fontSize: 16.w, // 符号小
                                    fontWeight: FontWeight.w600,
                                    color: Color.fromRGBO(34, 11, 15, 0.80),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 16.w),
                  Text(
                    "大约${controller.formatDuration(controller.waitTime.value)}后成功",
                    style: TextStyle(
                      fontSize: 16.w,
                      color: Color.fromRGBO(34, 11, 15, 0.8),
                      height: 1.7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    "请勿熄屏或退出界面",
                    style: TextStyle(
                      fontSize: 16.w,
                      color: Color.fromRGBO(34, 11, 15, 0.4),
                      height: 1.5,
                    ),
                  ),
                ],
              )
            : Stack(
                children: [
                  ClipRRect(
                    // borderRadius: BorderRadius.circular(16.w),
                    child: !controller.mergeResultUrl.value.contains('.mp4')
                        ? AICacheImage(
                            cachedImageUrl: controller.mergeResultUrl.value,
                            fit: BoxFit.cover,
                            imageLoadingPlaceholder: (context, url) {
                              return Container(
                                decoration: BoxDecoration(
                                  // borderRadius: BorderRadius.circular(14.w),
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
                          )
                        : _buildCoverVideo(
                            controller.videoController!,
                            Key(controller.mergeResultUrl.value),
                            useScreenWidth: true,
                          ),
                  ),
                  if (controller.wmObj.value.wmUrl.isNotEmpty)
                    Positioned(
                      bottom: 20.w,
                      left: 20.w,
                      child: AICacheImage(
                        cachedImageUrl: controller.wmObj.value.wmUrl,
                        width: 40.w,
                        fit: BoxFit.fitWidth,
                        imageLoadingPlaceholder: (context, url) {
                          return Container();
                        },
                      ),
                    ),
                ],
              ),
      );
    });
  }

  /* 底部按钮（文案居中 + 图标居右） */
  Widget _buildFooter(BuildContext context) {
    return Container(
      height: 114.w,
      padding: EdgeInsets.only(
        top: 16.w,
        left: 16.w,
        right: 16.w,
        bottom: 42.w,
      ),
      color: Colors.white,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: HexColor('#FF728E'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.w),
          ),
          elevation: 0,
          minimumSize: Size(double.infinity, 48.w),
        ),
        onPressed: () async {
          BluTool.track('app_activity', {
            'activity_name': '素材使用',
            'activity_state': '保存作品',
            'object_string1': controller.itemList.value.templateName,
            'object_string2': controller.itemList.value.templateId.toString(),
            'object_string3':
                controller.itemList.value.sourceType == 'ImageFaceSwap'
                ? '图片'
                : '视频',
            'object_string4': controller.itemList.value.itemId.toString(),
            'object_string5': controller.itemList.value.mainId.toString(),
          });
          // 下载图片和视频
          controller.mergeResultUrl.value.contains('.mp4')
              ? controller.wmObj.value.open
                    ? VideoWatermark.addWatermark(
                        videoPath: controller.mergeResultUrl.value,
                        watermarkUrl: controller.wmObj.value.wmUrl,
                      )
                    : VideoSaver.saveVideo(controller.mergeResultUrl.value)
              : ImageSaver.saveImage(
                  controller.wmObj.value.open
                      ? await ImageWatermark.addNetworkWatermark(
                          controller.mergeResultUrl.value,
                          controller.wmObj.value.wmUrl,
                        )
                      : controller.mergeResultUrl.value,
                ); // 将图片下载到本地
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.download, size: 20.w, color: Colors.white),
            SizedBox(width: 8.w), // 图标与文字间距
            Text(
              '保存到相册',
              style: TextStyle(
                fontSize: 16.w,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
