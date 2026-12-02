import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ttfluttersdk/pages/ai_erase/guide/controller/erase_guide_controller.dart';
import 'package:ttfluttersdk/pages/home/model/home_banner.dart';
import 'package:ttfluttersdk/pages/home/service/home_service.dart';
import 'package:ttfluttersdk/pages/module/model/module_category_model.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/pages/module/service/module_service.dart';
import 'package:ttfluttersdk/pages/module/controller/module_controller.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/pages/tab_main/controller/tab_main_controller.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';
import 'package:ttfluttersdk/util/native/image_picker_util.dart';
import 'package:ttfluttersdk/util/store1/pre_tool.dart';

var isEnterd = false;

class HomeController extends GetxController {
  final RxInt currentBanner = 0.obs;
  final CarouselSliderController carouselController =
      CarouselSliderController();

  var bannerList = <BannerItemSubModel>[].obs;

  var homeRecords = <ModuleRecord>[].obs;

  var name = ''.obs;

  @override
  void onInit() async {
    super.onInit();





 
  }

  @override
  void onReady() async {
    super.onReady();

    try {
      await loadBannerList();
    } catch (e, stackTrace) {
      print('loadBannerList 失败: $e');
      print('堆栈跟踪: $stackTrace');
    }

    try {
      await loadAnyData();
    } catch (e, stackTrace) {
      print('loadAnyData 失败: $e');
      print('堆栈跟踪: $stackTrace');
    }

  }




  Future<void> loadBannerList() async {
    try {
      BannerUsedModel bannerModel = await HomeService().getBannerList();
      print('bannerModel: ${bannerModel}');
      final list = bannerModel.itemDtoList ?? [];
      bannerList.value = list;
      print('bannerList: ${bannerList.length}'); // BannerItemSubModel 类型
    } catch (e, stackTrace) {
      print('loadBannerList 异常: $e');
      print('堆栈跟踪: $stackTrace');
      rethrow;
    }
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// banner页面改变回调
  void onBannerChanged(int index, CarouselPageChangedReason reason) {
    if (bannerList.isNotEmpty) {
      // carousel_slider 在启用无限滚动时，index 已经是正确的索引
      currentBanner.value = index;
    }
  }

  loadAnyData() async {
    try {
      ModuleCategoryModel model = await ModuleService().getCategoryData(type :9);
      var categoriDAction = '';
      if (model.categoryList != null && model.categoryList!.isNotEmpty) {
        final item = model.categoryList!.first;
        categoriDAction = item.id.toString();
        name.value = item.name ?? '';
      }

      ModuleTemplateModel temModel = await ModuleService()
          .getCategoryTemplateList(
            categoryIdStr: categoriDAction,
            pageNum: 1,
            pageSize: 20,
          );
      homeRecords.value = temModel.records ?? [];
      print("homeRecords.length ====> ${homeRecords.length}");
    } catch (e, stackTrace) {
      print('loadAnyData 异常: $e');
      print('堆栈跟踪: $stackTrace');
      rethrow;
    }
  }

  // ========================================== Event ==========================================

  /// Banner点击事件
  /// [bannerItem] banner项模型，包含跳转类型、跳转ID等信息
  void onBannerItemClick(BannerItemSubModel bannerItem) async {
    print('onBannerItemClick: ${bannerItem.itemTitle}');
    print('itemJumpType: ${bannerItem.itemJumpType}');
    print('itemJumpId: ${bannerItem.itemJumpId}');
    print('moduleType: ${bannerItem.moduleType}');
    print('prdId: ${bannerItem.prdId}');

    if (bannerItem.itemJumpType == 2) {
      /// 跳转链接
      /// 1. 擦除引导页

      if (bannerItem.itemJumpId == 'meili://erase') {
        // 跳转擦除逻辑

        TraceProcess.beautyAciton(1, 1, '', '活动banner');
        // Get.toNamed(RouteName.eraseGuidePage);
        eraseAiAction(isFormBanner: true);
      }
    }

    if (bannerItem.itemJumpType == 1) {
      final categoryId = bannerItem.itemJumpId ?? '';

      // 切换到模板 tab（索引 1）
      if (Get.isRegistered<TabMainController>()) {
        final tabController = Get.find<TabMainController>();
        tabController.switchTab(1);

        // 等待一下，确保 ModuleController 已经初始化
        await Future.delayed(const Duration(milliseconds: 300));

        // 尝试获取 ModuleController 并切换分类
        if (Get.isRegistered<ModuleController>()) {
          final moduleController = Get.find<ModuleController>();

          // 在分类列表中查找匹配的 categoryId
          if (categoryId.isNotEmpty &&
              moduleController.categoryList.isNotEmpty) {
            final categoryIdInt = int.tryParse(categoryId);
            if (categoryIdInt != null) {
              final categoryIndex = moduleController.categoryList.indexWhere(
                (category) => category.id == categoryIdInt,
              );

              // 如果找到匹配的分类，切换到该分类
              if (categoryIndex != -1) {
                await moduleController.switchCategory(categoryIndex);
              }
            }
          }
        }
      }
    }

    if (bannerItem.itemJumpType == 7) {
      /// 模板空白页列表
      /// 换脸 模板列表
      /// 跳转模块
      final categoryId = bannerItem.itemJumpId ?? '';
      if (categoryId.isNotEmpty) {
        Get.toNamed(
          RouteName.templateListPage,
          arguments: {
            'categoryId': categoryId,
            'title': bannerItem.itemTitle ?? '',
          },
        );
      }
    }

    if (bannerItem.itemJumpType == 5) {
      //     final categoryId = bannerItem.itemJumpId ?? '';
      // if (categoryId.isNotEmpty) {
      //   Get.toNamed(
      //     RouteName.templateListPage,
      //     arguments: {'categoryId': categoryId, 'title': '模板'},
      //   );
      // }
      // / 单个模板详情
      final id = bannerItem.itemJumpId ?? '';
      final model = await HomeService().getSingleTemplateDetail(
        id: int.parse(id),
      );
      Get.toNamed(
        RouteName.moduleDetail,
        arguments: {
          "moduleIndex": 0,
          "moduleRecords": [model],
        },
      );
    }
  }

  /// 点击图片左边 相册导入
  onPhotoLeftClick() async {
    print("onPhotoLeftClick");

    // TODO: 实现左边点击事件
        TraceProcess.beautyAciton(1, 1, '', '相册导入');

    final photo = await getPhotoFromAlbum();
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.faceControlPage,
        arguments: {'index': 0, 'photo': photo, 'souce': '相册导入'},
      );
    }
  }

  /// 点击图片右边  拍照
  onPhotoRightClick() async {
    print("onPhotoRightClick");

    // 1. 检查相机权限
    PermissionStatus cameraStatus = await Permission.camera.status;

    // 2. 如果第一次，请求权限
    if (cameraStatus.isDenied) {
      cameraStatus = await Permission.camera.request();
    }

    // 3. 如果有权限，调用相机选择图片
    if (cameraStatus.isGranted) {
              TraceProcess.beautyAciton(1, 1, '', '相机拍摄');

      final photoModel = await ImagePickerUtil().pickImageFromCameraBackModel();
      final photo = photoModel?.sourceUrl ?? '';
      final photoMd5 = photoModel?.photoMd5 ?? '';
      print('photo: $photo, photoMd5: $photoMd5');
      if (photo.isNotEmpty) {
        // 执行跳转，类似 onPhotoLeftClick 的实现
        Get.toNamed(
          RouteName.faceControlPage,
          arguments: {'index': 0, 'photo': photo},
        );
      }
    } else {
      // 4. 如果没有权限，弹框提示去开通相机权限
      Get.dialog(
        AlertDialog(
          title: const Text('需要相机权限'),
          content: const Text('请前往设置中开启相机权限，以便使用拍照功能'),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                openAppSettings(); // 打开应用设置页面
              },
              child: const Text('去设置'),
            ),
          ],
        ),
      );
    }
  }
  /// ai 美颜美妆点击
  aiFaceClick() async {
    print("aiFaceClick");

    // loadAnyData();
    TraceProcess.beautyAciton(1, 1, '', '首页美颜');
    final photo = await getPhotoFromAlbum();
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.faceControlPage,
        arguments: {'index': 0, 'photo': photo, 'souce': '首页美颜'},
      );
    }
  }

  getPhotoFromAlbum() async {
    // return 'https://fasthuyitool.jidiandian.cn/ai/camera/result/20251230/1767088461222_oo8wg.jpg';
    final photoModel = await ImagePickerUtil().pickImageFromAlbumBackModel();
    final photo = photoModel?.sourceUrl ?? '';
    print('photo: $photo');
    if ( photo.isNotEmpty) {
      return photo;
    }
    return "";
  }

  /// 照片调节
  phtotoControlCLick() async {
    print("phtotoControlCLICK");
    TraceProcess.beautyAciton(1, 1, '', '首页调节');
    final photo = await getPhotoFromAlbum();
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.faceControlPage,
        arguments: {'index': 1, 'photo': photo, 'souce': '首页调节'},
      );
    }
  }

  photoCamera() async {
    print("photoCameraCLICK");
    final photo = await getPhotoFromAlbum();
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.faceControlPage,
        arguments: {'index': 1, 'photo': photo, 'souce': '首页调节'},
      );
    }
  }

  /// 滤镜
  filterItemClick() async {
    print("filterItemClick");
    TraceProcess.beautyAciton(1, 1, '', '首页滤镜');
    final photo = await getPhotoFromAlbum();
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.faceControlPage,
        arguments: {'index': 1, 'photo': photo, 'type': 'filter', 'souce': '首页滤镜'},
      );
    }
  }

  /// 高清点击跳转
  hightSiluetteClick() async {
    print("hightSiluetteClick");
    TraceProcess.beautyAciton(1, 1, '', '首页高清');
    final photoModel = await ImagePickerUtil().pickImageFromAlbumBackModel();
    final photo = photoModel?.sourceUrl ?? '';
    final photoMd5 = photoModel?.photoMd5 ?? '';
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.hdEnhancePage,
        arguments: {'photo': photo, 'photoMd5': photoMd5, 'souce': '首页高清'},
      );
    }
  }

  /// 抠图点击跳转
  koutuClick() async {
    print("koutuClick");
    if (!mlIsVip) {
      await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
      if (!mlIsVip) {
        return;
      }
    }
        TraceProcess.beautyAciton(1, 1, '', '首页抠图');

    final photoModel = await ImagePickerUtil().pickImageFromAlbumBackModel();
    final photo = photoModel?.sourceUrl ?? '';
    final photoMd5 = photoModel?.photoMd5 ?? '';
    print('photo: $photo');
    if (photo.isNotEmpty) {
      Get.toNamed(
        RouteName.imageCropPage,
        arguments: {'photo': photo, 'photoMd5': photoMd5, 'souce': '首页抠图'},
      );
    }
  }

  /// 擦除点击跳转
  eraseAiAction({bool isFormBanner = false}) async {
    print("eraseAiActionCLICK");

    // Get.toNamed(RouteName.eraseGuidePage);
    // return;

    // 检查是否已经看过引导页
    final hasSeenGuide = await EraseGuideController.hasSeenGuide();

    if (!hasSeenGuide) {
      // 第一次进入，显示引导页
      Get.toNamed(RouteName.eraseGuidePage);
    } else {
      // 已经看过引导，直接选择图片并跳转到擦除编辑页
      if (isFormBanner) {
        TraceProcess.beautyAciton(1, 1, '', '活动banner');
      } else {
        TraceProcess.beautyAciton(1, 1, '', '首页擦除');
      }
      final photoModel = await ImagePickerUtil().pickImageFromAlbumBackModel();
      final photo = photoModel?.sourceUrl ?? '';
      final photoMd5 = photoModel?.photoMd5 ?? '';
      print('photo: $photo');
      if (photo.isNotEmpty) {
        Get.toNamed(
          RouteName.eraseEditorPage,
          arguments: {'photo': photo, 'photoMd5': photoMd5, 'souce': '首页擦除'},
        );
      }
    }
  }
}
