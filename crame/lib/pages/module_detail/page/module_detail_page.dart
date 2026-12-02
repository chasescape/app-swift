import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/module_detail/controller/module_detail_controller.dart';
import 'package:ttfluttersdk/pages/module_detail/view/module_detail_center_page.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/app_route_observer.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';
import 'package:ttfluttersdk/util/native/image_picker_util.dart';

class ModuleDetailPage extends StatefulWidget {
  const ModuleDetailPage({super.key});

  @override
  State<ModuleDetailPage> createState() => _ModuleDetailPageState();
}

class _ModuleDetailPageState extends State<ModuleDetailPage> with RouteAware {
  // ModuleDetailPage({super.key});
  final controller = Get.find<ModuleDetailController>(); // ← 取控制器
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: controller.currentModuleIndex.value,
    );
    // 延迟打印，确保路由已经完成
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final route = ModalRoute.of(context);
      print(
        '🔵 [ModuleDetail] initState 后 - ModalRoute.name: ${route?.settings.name}',
      );
      print(
        '🔵 [ModuleDetail] initState 后 - Get.currentRoute: ${Get.currentRoute}',
      );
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
      // controller.videoController?.pause();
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
  void didPopNext() {
    if (controller.isHasInitVideo.value) {
      controller.videoController?.play();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    // 视频资源由 controller.onClose 统一释放，这里只暂停
    if (controller.isHasInitVideo.value) {
      controller.videoController?.pause();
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

  merge() {
    if (controller.isHasInitVideo.value) {
      controller.videoController?.pause();
    }

    // 使用 ModalRoute 获取真实的当前路由（Get.currentRoute 在弹框关闭后可能不准确）
    final realCurrentRoute =
        ModalRoute.of(context)?.settings.name ?? RouteName.moduleDetail;
    print('🟢 [ModuleDetail] 当前路由: $realCurrentRoute');
    // 使用 Get.toNamed 跳转，确保模板详情页保留在路由栈中

    if (controller.isNolimiteFace) {
      Get.toNamed(
        RouteName.mergeResult,
        arguments: {
          // 这里传选中的那个模板过去，如果是视频默认是第1个
          "itemList":
              controller.itemListArray[controller
                  .currentModuleIndex
                  .value][controller.selectedPicIndex.value],
          "digital": controller.isMultiple.value
              ? controller.localUserPhotosNoLimite
                    .where(
                      (item) => controller.currentPhotoIdxs.contains(
                        controller.localUserPhotosNoLimite.indexOf(item),
                      ),
                    )
                    .toList()
              : controller.localUserPhotos[controller.currentPhotoIdx.value],
          "moduleMergeType": controller.moduleMergeType,
        },
      );
    } else {
      Get.toNamed(
        RouteName.mergeResult,
        arguments: {
          // 这里传选中的那个模板过去，如果是视频默认是第1个
          "itemList":
              controller.itemListArray[controller
                  .currentModuleIndex
                  .value][controller.selectedPicIndex.value],
          "digital": controller.isMultiple.value
              ? controller.localUserPhotos
                    .where(
                      (item) => controller.currentPhotoIdxs.contains(
                        controller.localUserPhotos.indexOf(item),
                      ),
                    )
                    .toList()
              : controller.localUserPhotos[controller.currentPhotoIdx.value],
          "moduleMergeType": controller.moduleMergeType,
        },
      );
    }

    Get.toNamed(
      RouteName.mergeResult,
      arguments: {
        // 这里传选中的那个模板过去，如果是视频默认是第1个
        "itemList":
            controller.itemListArray[controller
                .currentModuleIndex
                .value][controller.selectedPicIndex.value],
        "digital": controller.isMultiple.value
            ? controller.localUserPhotos
                  .where(
                    (item) => controller.currentPhotoIdxs.contains(
                      controller.localUserPhotos.indexOf(item),
                    ),
                  )
                  .toList()
            : controller.localUserPhotos[controller.currentPhotoIdx.value],
        "moduleMergeType": controller.moduleMergeType,
      },
    );

    print('🟢 [ModuleDetail] 跳转后 - 当前路由: ${Get.currentRoute}');
    print('🟢 [ModuleDetail] 跳转后 - 上一个路由: ${Get.previousRoute}');
  }

  //// 判断是否会员
  //// 1、是会员，判断要不要绑定手机号
  ///     a、不要  -》 去合成
  ///     b、要  -》 判断有没有绑定
  ///                有绑定 -》 去合成  没绑定 -》 打开绑定确认弹窗
  ///                                          去绑定 -》 打开绑定页面
  ///                                          不去   -》 判断能否直接合成，能就去调，不能就停在页面
  //// 2、不是会员 -》 直接去会员页
  mergeJudge() async {
    // 有绑定
    var hasBind = await controller.getPhoneBindStatus();
    if (hasBind) {
      // 直接去合成
      merge();
    } else {
      // 没绑定，弹绑定弹窗
      var showDialog = await controller.getShowLoginStatus();
      if (showDialog) {
        BluTool.track('app_activity', {
          'activity_name': '手机号绑定',
          'activity_state': '弹窗展示',
        });
        var dialogStatus = await showBindDialog();

        /// 绑定后的操作在别的位置已经做了
        if (dialogStatus == 'skip') {
          // 用户选择暂不绑定
          var mustBind = await controller.getMustBindStatus();
          if (!mustBind) {
            // Get.back();
            merge();
          } else {
            // 必须要绑定才能去合成，直接留在页面就行，不做操作
          }
        }
      } else {
        merge();
      }
    }
  }

  getPhoto(BuildContext context) async {
    BluTool.track('app_activity', {
      'activity_name': '素材详情页展示',
      'activity_state': '添加人脸',
      'object_string1': controller
          .recordList[controller.currentModuleIndex.value]
          .templateName,
      'object_string2': controller
          .recordList[controller.currentModuleIndex.value]
          .templateId
          .toString(),
      'object_string3':
          controller
                  .recordList[controller.currentModuleIndex.value]
                  .sourceType ==
              'ImageFaceSwap'
          ? '图片'
          : '视频',
      'object_string4': controller
          .recordList[controller.currentModuleIndex.value]
          .itemId
          .toString(),
      'object_string5': controller
          .recordList[controller.currentModuleIndex.value]
          .mainId
          .toString(),
    });
    var photo = await ImagePickerUtil().pickImageFromAlbum(
      isAuth: controller.isNolimiteFace ? false : true,
      isNoLimite: controller.isNolimiteFace,
    );

    BluTool.track('app_activity', {
      'activity_name': '素材详情页展示',
      'activity_state': '上传图片',
      'object_string1': controller
          .recordList[controller.currentModuleIndex.value]
          .templateName,
      'object_string2': controller
          .recordList[controller.currentModuleIndex.value]
          .templateId
          .toString(),
      'object_string3':
          controller
                  .recordList[controller.currentModuleIndex.value]
                  .sourceType ==
              'ImageFaceSwap'
          ? '图片'
          : '视频',
      'object_string4': controller
          .recordList[controller.currentModuleIndex.value]
          .itemId
          .toString(),
      'object_string5': controller
          .recordList[controller.currentModuleIndex.value]
          .mainId
          .toString(),
    });
    print("我上传的照片：${photo}");
    controller.getLocalUserPhotos();
    controller.getLocalUserPhotosNoLimite();
    if (photo != null) {
      if (!mounted) return;
      if (controller.isAddFaceModalShow.value == true) {
        Get.back(); // 拿到照片关闭上传弹窗
        setState(() {
          controller.isAddFaceModalShow.value = false;
        });
      }

      if (controller.isNolimiteFace) {
        if (controller.localUserPhotosNoLimite.length == 1 &&
            controller.isFaceListModalShow.value == false) {
          // ignore: use_build_context_synchronously
          showFaceList(context, controller);
        }
      } else {
        if (controller.localUserPhotos.length == 1 &&
            controller.isFaceListModalShow.value == false) {
          // ignore: use_build_context_synchronously
          showFaceList(context, controller);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        return Column(
          children: [
            _buildHeader(context, controller),
            Expanded(child: _buildScrollImage(controller)),
            _buildFooter(context, controller),
          ],
        );
      }),
    );
  }

  /* 顶部标题栏（居中） */
  Widget _buildHeader(BuildContext context, ModuleDetailController controller) {
    if (controller.recordList.isEmpty) {
      return Container();
    }
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 92.w,
      padding: EdgeInsets.only(top: 44.w, left: 16.w, right: 16.w),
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
                Navigator.pop(context);
                BluTool.track('app_activity', {
                  'activity_name': '素材详情页展示',
                  'activity_state': '返回',
                  'object_string1': controller
                      .recordList[controller.currentModuleIndex.value]
                      .templateName,
                  'object_string2': controller
                      .recordList[controller.currentModuleIndex.value]
                      .templateId
                      .toString(),
                  'object_string3':
                      controller
                              .recordList[controller.currentModuleIndex.value]
                              .sourceType ==
                          'ImageFaceSwap'
                      ? '图片'
                      : '视频',
                  'object_string4': controller
                      .recordList[controller.currentModuleIndex.value]
                      .itemId
                      .toString(),
                  'object_string5': controller
                      .recordList[controller.currentModuleIndex.value]
                      .mainId
                      .toString(),
                });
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
                controller
                    .recordList[controller.currentModuleIndex.value]
                    .templateName,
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

  /* 中间大图 + 底部置底图片列表 */
  Widget _buildScrollImage(ModuleDetailController controller) {
    if (controller.recordList.isEmpty) {
      return Container();
    }
    return PageView.builder(
      scrollDirection: Axis.vertical, // 垂直方向滚动
      itemCount: controller.moduleRecords.length,
      controller: _pageController,
      onPageChanged: (index) {
        // 翻页结束后更新当前数据索引
        if (index != controller.currentModuleIndex.value) {
          controller.currentModuleIndex.value = index;
          // 通过 loadRecordByIdx 统一处理切换逻辑（已加载过的不会重复请求）
          controller.loadRecordByIdx(index);

          BluTool.track('app_activity', {
            'activity_name': '素材详情页展示',
            'activity_state': '上下滑动',
            'object_string1': controller.moduleRecords[index].templateName,
            'object_string2': controller.moduleRecords[index].templateId
                .toString(),
            'object_string3':
                controller.moduleRecords[index].sourceType == 'ImageFaceSwap'
                ? '图片'
                : '视频',
            'object_string4': controller.moduleRecords[index].itemId.toString(),
            'object_string5': controller.moduleRecords[index].mainId.toString(),
          });
        }
      },
      itemBuilder: (context, index) {
        return ModuleDetailCenterPage(currentModuleIndex: index);
      },
    );
  }

  /* 底部按钮（文案居中 + 图标居右） */
  Widget _buildFooter(BuildContext context, ModuleDetailController controller) {
    if (controller.recordList.isEmpty) {
      return Container();
    }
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
        onPressed: () {
          BluTool.track('app_activity', {
            'activity_name': '素材详情页展示',
            'activity_state': '点击制作',
            'object_string1': controller
                .recordList[controller.currentModuleIndex.value]
                .templateName,
            'object_string2': controller
                .recordList[controller.currentModuleIndex.value]
                .templateId
                .toString(),
            'object_string3':
                controller
                        .recordList[controller.currentModuleIndex.value]
                        .sourceType ==
                    'ImageFaceSwap'
                ? '图片'
                : '视频',
            'object_string4': controller
                .recordList[controller.currentModuleIndex.value]
                .itemId
                .toString(),
            'object_string5': controller
                .recordList[controller.currentModuleIndex.value]
                .mainId
                .toString(),
          });

          if (controller.isNolimiteFace) {
            if (controller.localUserPhotosNoLimite.isEmpty) {
              showAddFace(context);
            } else {
              showFaceList(context, controller);
            }
          } else {
            if (controller.localUserPhotos.isEmpty) {
              showAddFace(context);
            } else {
              showFaceList(context, controller);
            }
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '立即制作',
              style: TextStyle(
                fontSize: 16.w,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Image.asset(
                'assets/module/btn_arrow_icon.png',
                width: 24.w,
                height: 24.w,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showAddFace(BuildContext context) {
    controller.isAddFaceModalShow.value = true;
    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          return Container(
            width: MediaQuery.of(context).size.width,
            height: 306.w, // 弹框高度
            padding: EdgeInsets.only(top: 16.w, left: 16.w, right: 16.w),
            decoration: BoxDecoration(
              color: HexColor("#ffffff"),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24.w),
                topRight: Radius.circular(24.w),
              ),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 38.w,
                      margin: EdgeInsets.only(top: 10.w),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            top: 14.w,
                            child: Image.asset(
                              'assets/module/modal_title_deco.png',
                              width: 124.w,
                              height: 24.w,
                            ),
                          ),
                          Positioned.fill(
                            top: 0,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Text(
                                "请添加人脸照片",
                                style: TextStyle(
                                  fontSize: 17.w,
                                  height: 1.3,
                                  color: Color.fromRGBO(34, 11, 15, 0.8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '为了保证最佳效果，请按要求上传照片',
                      style: TextStyle(
                        fontSize: 14.w,
                        color: Color.fromRGBO(34, 11, 15, 0.6),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 16.w),
                      child: Image.asset(
                        'assets/module/photo_demo.png',
                        width: 322.w,
                        height: 84.w,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 24.w),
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
                          await getPhoto(context);
                        },
                        child: Text(
                          '拍照/上传照片',
                          style: TextStyle(
                            fontSize: 16.w,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Positioned(
                  top: 0.w,
                  right: 0.w,
                  child: GestureDetector(
                    onTap: () {
                      Get.back();

                      setState(() {
                        controller.isFaceListModalShow.value = false;
                      });
                    },
                    child: Image.asset(
                      'assets/module/close_icon.png',
                      width: 26.w,
                      height: 26.w,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void showFaceList(BuildContext context, ModuleDetailController controller) {
    controller.isFaceListModalShow.value = true;
    controller.currentPhotoIdx.value = 0;
    controller.currentPhotoIdxs.value = [];
    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          return Container(
            width: MediaQuery.of(context).size.width,
            height: 258.w, // 弹框高度
            padding: EdgeInsets.only(top: 16.w, left: 16.w, right: 16.w),
            decoration: BoxDecoration(
              color: HexColor("#ffffff"),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24.w),
                topRight: Radius.circular(24.w),
              ),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 30.w,
                      margin: EdgeInsets.only(top: 10.w),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            top: 15.w,
                            child: Image.asset(
                              'assets/module/modal_title_deco_2.png',
                              width: 113.w,
                              height: 14.w,
                            ),
                          ),
                          Positioned.fill(
                            top: 0,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                color: Colors.white,
                                child: Text(
                                  controller.isMultiple.value
                                      ? "请选择${controller.minPhotoNum.value}${controller.maxPhotoNum.value == controller.minPhotoNum.value ? "" : "~${controller.maxPhotoNum.value}"}张${controller.isNolimiteFace ? "数字形象" : "人脸"}照片"
                                      : "请选择${controller.isNolimiteFace ? "数字形象" : "人脸"}照片",
                                  style: TextStyle(
                                    fontSize: 17.w,
                                    height: 1.3,
                                    color: Color.fromRGBO(34, 11, 15, 0.8),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    ////
                    // 新增横向照片栏
                    Container(
                      margin: EdgeInsets.only(top: 24.w),
                      height: 50.w, // 整个区域高度
                      child: Row(
                        children: [
                          // 左侧固定：添加按钮 + 分隔线
                          Visibility(
                            visible: !controller.deleteMode.value,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    if (controller.isNolimiteFace) {
                                      if (controller
                                          .localUserPhotosNoLimite
                                          .isEmpty) {
                                        Get.back();
                                        setState(() {
                                          controller.isFaceListModalShow.value =
                                              false;
                                        });
                                        showAddFace(context);
                                      } else {
                                        await getPhoto(context);
                                      }
                                    } else {
                                      if (controller.localUserPhotos.isEmpty) {
                                        Get.back();
                                        setState(() {
                                          controller.isFaceListModalShow.value =
                                              false;
                                        });
                                        showAddFace(context);
                                      } else {
                                        await getPhoto(context);
                                      }
                                    }
                                  },
                                  child: Container(
                                    width: 50.w,
                                    height: 50.w,
                                    decoration: BoxDecoration(
                                      color: HexColor('#F5F5F5'),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Image.asset(
                                      'assets/module/add_digital.png',
                                      width: 50.w,
                                      height: 50.w,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Container(
                                  width: 1.w,
                                  height: 40.w,
                                  color: HexColor('#DDDDDD'),
                                ),
                                SizedBox(width: 12.w),
                              ],
                            ),
                          ),

                          // 右侧可滚动列表
                          Expanded(
                            child: Obx(
                              () => ListView.separated(
                                padding: EdgeInsets.zero,
                                scrollDirection: Axis.horizontal,
                                itemCount: controller.isNolimiteFace
                                    ? controller.localUserPhotosNoLimite.length
                                    : controller.localUserPhotos.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(width: 12.w),
                                itemBuilder: (_, idx) {
                                  final item = controller.isNolimiteFace
                                      ? controller.localUserPhotosNoLimite[idx]
                                      : controller.localUserPhotos[idx];
                                  var isSelected = false;
                                  if (controller.isMultiple.value) {
                                    // 多张人脸
                                    isSelected =
                                        !controller.deleteMode.value &&
                                        controller.currentPhotoIdxs.any(
                                          (item) => item == idx,
                                        );
                                  } else {
                                    isSelected =
                                        !controller.deleteMode.value &&
                                        controller.currentPhotoIdx.value == idx;
                                  }
                                  return GestureDetector(
                                    onLongPress: () {
                                      setState(() {
                                        controller.deleteMode.value = true;
                                      });
                                    },
                                    onTap: () {
                                      if (controller.isMultiple.value) {
                                        // 多张人脸
                                        if (controller.currentPhotoIdxs.any(
                                          (item) => item == idx,
                                        )) {
                                          // 存在的删除
                                          setState(() {
                                            controller.currentPhotoIdxs
                                                .removeWhere(
                                                  (item) => item == idx,
                                                );
                                          });
                                        } else {
                                          setState(() {
                                            controller.currentPhotoIdxs.add(
                                              idx,
                                            );
                                          });
                                        }
                                      } else {
                                        setState(() {
                                          controller.currentPhotoIdx.value =
                                              idx;
                                        });
                                      }
                                    },
                                    child: Stack(
                                      alignment: Alignment.bottomRight,
                                      children: [
                                        // 圆形图片
                                        Container(
                                          width: 50.w,
                                          height: 50.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected
                                                  ? HexColor('#FFE60D')
                                                  : Colors.transparent,
                                              width: 2.w,
                                            ),
                                          ),
                                          child: ClipOval(
                                            child: AICacheImage(
                                              cachedImageUrl: item.sourceUrl,
                                              fit: BoxFit.cover,
                                              imageLoadingPlaceholder:
                                                  (context, url) {
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        // borderRadius: BorderRadius.circular(14.w),
                                                        gradient: LinearGradient(
                                                          colors: [
                                                            const Color.fromARGB(
                                                              255,
                                                              197,
                                                              147,
                                                              197,
                                                            ),
                                                            Colors.white,
                                                          ],
                                                          begin: Alignment
                                                              .topCenter,
                                                          end: Alignment
                                                              .bottomCenter,
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withOpacity(
                                                                  0.06,
                                                                ),
                                                            blurRadius: 8,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  4,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                            ),
                                          ),
                                        ),
                                        // 选中图标
                                        if (isSelected)
                                          Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: SizedBox(
                                              width: 16.w,
                                              height: 16.w,
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  // 黑圆底
                                                  Icon(
                                                    Icons.circle,
                                                    size: 16.w,
                                                    color: HexColor('#220B0F'),
                                                  ),
                                                  // 黄勾
                                                  Icon(
                                                    Icons.check,
                                                    size: 12.w, // 比底略小，看起来居中
                                                    color: HexColor('#FFE60D'),
                                                    weight: 900, // 加粗勾
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ), // 删除图标（红底白叉）——仅在删除模式显示
                                        if (controller.deleteMode.value)
                                          Positioned(
                                            right: 0,
                                            top: 0,
                                            child: GestureDetector(
                                              onTap: () async {
                                                await controller
                                                    .delLocalUserPhotos(item);
                                                if (idx ==
                                                    controller
                                                        .currentPhotoIdx
                                                        .value) {
                                                  setState(() {
                                                    controller
                                                            .currentPhotoIdx
                                                            .value =
                                                        0;
                                                  });
                                                }
                                                // if (controller
                                                //     .localUserPhotos
                                                //     .isEmpty) {
                                                //   setState(() {
                                                //     controller
                                                //             .deleteMode
                                                //             .value =
                                                //         false;
                                                //   });
                                                // }
                                              },
                                              child: Container(
                                                width: 18.w,
                                                height: 18.w,
                                                decoration: const BoxDecoration(
                                                  color: Colors.red,
                                                  shape: BoxShape.circle,
                                                ),
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  Icons.close,
                                                  size: 12.w,
                                                  weight: 900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 24.w),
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
                          if (controller.deleteMode.value) {
                            setState(() {
                              controller.deleteMode.value = false;
                            });
                            return;
                          }
                          if (controller.isNolimiteFace) {
                            if (controller.localUserPhotosNoLimite.isEmpty) {
                              EasyLoading.showError('请先上传人脸照片～');
                              return;
                            }
                          } else {
                            if (controller.localUserPhotos.isEmpty) {
                              EasyLoading.showError('请先上传人脸照片～');
                              return;
                            }
                          }

                          if (controller.isMultiple.value &&
                              (controller.currentPhotoIdxs.length <
                                  controller.minPhotoNum.value)) {
                            EasyLoading.showError(
                              '至少需要上传${controller.minPhotoNum.value}张照片哦～',
                            );
                            return;
                          }

                          if (controller.isMultiple.value &&
                              (controller.currentPhotoIdxs.length >
                                  controller.maxPhotoNum.value)) {
                            EasyLoading.showError(
                              '最多只能上传${controller.maxPhotoNum.value}张照片哦～',
                            );
                            return;
                          }

                          Get.back(); // 把立即制作弹窗关闭
                          setState(() {
                            controller.isFaceListModalShow.value = false;
                          });

                          var isBuyVip = false; // 非会员是否购买了会员回来

                          if (mlIsVip) {
                            // 是会员
                            // 进行判断
                            await mergeJudge();
                          } else {
                            // 不是会员
                            if (controller.isHasInitVideo.value) {
                              controller.videoController!.pause();
                            }
                            isBuyVip = await SubTool.toSubPage(
                              SubTransModel(
                                fromPostion: '立即制作',
                                templateId: controller
                                    .recordList[controller
                                        .currentModuleIndex
                                        .value]
                                    .templateId
                                    .toString(),
                                productId: controller
                                    .recordList[controller
                                        .currentModuleIndex
                                        .value]
                                    .itemId
                                    .toString(),
                                topID: controller
                                    .recordList[controller
                                        .currentModuleIndex
                                        .value]
                                    .mainId
                                    .toString(),
                              ),
                            );
                          }
                          if (isBuyVip) {
                            // 进行判断
                            await mergeJudge();
                          }
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              controller.deleteMode.value ? "退出编辑" : '立即制作',
                              style: TextStyle(
                                fontSize: 16.w,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Visibility(
                              visible: !controller.deleteMode.value,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Image.asset(
                                  'assets/module/btn_arrow_icon.png',
                                  width: 24.w,
                                  height: 24.w,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                Positioned(
                  top: 0.w,
                  right: 0.w,
                  child: GestureDetector(
                    onTap: () {
                      if (controller.deleteMode.value == true) {
                        setState(() {
                          controller.deleteMode.value = false;
                        });
                      } else {
                        Get.back();
                        setState(() {
                          controller.isFaceListModalShow.value = false;
                        });
                      }
                    },
                    child: Image.asset(
                      'assets/module/close_icon.png',
                      width: 26.w,
                      height: 26.w,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  Future<String> showBindDialog() async {
    Completer<String> completer = Completer();
    Get.defaultDialog(
      title: "手机号登陆？",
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
              "使用AI相关的功能需要完成绑定",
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
                    onTap: () async {
                      Get.back();
                      completer.complete('bind');
                      BluTool.track('app_activity', {
                        'activity_name': '手机号绑定',
                        'activity_state': '立即绑定',
                      });
                      // 去手机绑定页
                      if (controller.isHasInitVideo.value) {
                        controller.videoController!.pause();
                      }
                      var result = await Get.toNamed(RouteName.loginPage);
                      //  返回键back_icon  绑定成功is_bind
                      if (result == 'back_icon') {
                        // 直接点击返回键则不做操作
                      } else if (result == 'is_bind') {
                        await mergeJudge();
                      }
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
                          '立即绑定',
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
                      Get.back();
                      completer.complete('skip');
                      BluTool.track('app_activity', {
                        'activity_name': '手机号绑定',
                        'activity_state': '暂不绑定',
                      });
                      // 判断是否必须绑定才能合成
                      // 需要绑定才能合成，无需操作
                      // 不需要，那直接去合成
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
                          '暂不绑定',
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
    return completer.future;
  }
}
