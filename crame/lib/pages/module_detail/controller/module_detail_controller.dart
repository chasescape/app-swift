import 'dart:convert';

import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module_detail/model/module_template_detail_model.dart';
import 'package:ttfluttersdk/pages/module_detail/service/module_detail_service.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_manager.dart';
import 'package:video_player/video_player.dart';

enum ModuleMergeType { tengXunYun, huoShan, normal }

class ModuleDetailController extends GetxController {
  var selectedPicIndex = 0.obs; // 详情列表索引 -- itemList内为图片时
  var currentModuleIndex = 0.obs; // 当前模板索引 -- 上下滑动时使用
  var moduleRecords = [].obs; // 上个页面已经获取的模板列表数据
  final recordList = <ModuleDetailRecord>[].obs;

  var itemListArray = <List<ItemList>>[].obs;

  var isVideo = false.obs;
  var currentVideoUrl = ''.obs;
  // 视频控制器缓存，按页面索引存储（响应式，视频初始化完成后自动通知UI刷新）
  final videoControllerMap = <int, VideoPlayerController>{}.obs;
  VideoPlayerController? videoController;
  var isHasInitVideo = false.obs;

  // 记录每个页面是否已加载过详情，避免重复请求
  final Set<int> _loadedIndexes = {};
  // 记录正在加载中的索引，防止并发重复请求
  final Set<int> _loadingIndexes = {};

  /// 详情上下滑动切换
  var initialPosition = 0.0.obs; // 初始触摸位置
  var currentPosition = 0.0.obs; // 当前触摸位置

  /// 用户的数字形象 限制人脸
  var localUserPhotos = [].obs;

  /// 用户的数字形象 不限制人脸
  var localUserPhotosNoLimite = [].obs;
  var isMultiple = false.obs; // 是否多个人脸
  var moduleMergeType = ModuleMergeType.normal;
  

  /// 不限制人脸类型
  bool get isNolimiteFace => moduleMergeType == ModuleMergeType.huoShan;

  var currentPhotoIdx = 0.obs; // 单个人脸
  var minPhotoNum = 0.obs; // 至少几个
  var maxPhotoNum = 0.obs; // 最多几个
  var currentPhotoIdxs = [].obs; // 多个人脸
  var deleteMode = false.obs;

  /// 弹窗显隐
  var isAddFaceModalShow = false.obs;
  var isFaceListModalShow = false.obs;

  @override
  void onInit() {
    super.onInit();
    getLocalUserPhotos();
    getLocalUserPhotosNoLimite();
    // 提前在 onInit 中解析参数，确保 currentModuleIndex 在 widget initState 之前就设好
    final args = Get.arguments;
    if (args != null && args is Map<String, dynamic>) {
      if (args['moduleIndex'] is int) {
        final idx = args['moduleIndex'] as int;
        final moduleList = args['moduleRecords'] as List;
        currentModuleIndex.value = idx;
        moduleRecords.value = moduleList;
      }
    }
  }

  @override
  void onReady() {
    super.onReady();
    // 数据请求放在 onReady，此时 widget 已构建完成
    if (moduleRecords.isNotEmpty && recordList.isEmpty) {
      loadRecordByIdx(currentModuleIndex.value);
    }
    if (moduleRecords.isNotEmpty) {
      BluTool.track('app_activity', {
        'activity_name': '素材详情页展示',
        'activity_state': '展示',
        'object_string1':
            moduleRecords[currentModuleIndex.value].templateName,
        'object_string2': moduleRecords[currentModuleIndex.value].templateId
            .toString(),
        'object_string3':
            moduleRecords[currentModuleIndex.value].sourceType ==
                'ImageFaceSwap'
            ? '图片'
            : '视频',
        'object_string4': moduleRecords[currentModuleIndex.value].itemId
            .toString(),
        'object_string5': moduleRecords[currentModuleIndex.value].mainId
            .toString(),
      });
    }
  }

  @override
  void onClose() {
    // 释放所有缓存的视频控制器
    final entries = Map<int, VideoPlayerController>.from(videoControllerMap);
    for (final vc in entries.values) {
      vc.pause();
      vc.dispose();
    }
    videoControllerMap.clear();
    videoController = null;
    isHasInitVideo.value = false;
    _loadedIndexes.clear();
    _loadingIndexes.clear();
    super.onClose();
  }

  /// 判断某个索引对应的模板是否是视频类型
  bool isVideoAtIndex(int index) {
    if (index < 0 || index >= itemListArray.length) return false;
    if (itemListArray[index].isEmpty) return false;
    return itemListArray[index][0].templateLink.contains('.mp4');
  }

  /// 根据 currentModuleIndex 从本页列表里取参并拉详情
  Future<void> loadRecordByIdx(int i) async {
    // 如果已经加载过，不重复请求
    if (_loadedIndexes.contains(i)) {
      // 但需要切换当前视频状态
      _switchToPage(i);
      return;
    }

    // 正在加载中，不重复发起请求
    if (_loadingIndexes.contains(i)) return;
    _loadingIndexes.add(i);

    // 1. 从本页列表里取当前项
    final current = moduleRecords[i];
    final categoryId = current.categoryId.toString();
    final templateId = current.templateId.toString();

    // 2. 拉详情
    final model = await ModuleDetailService().getTemplateDetail(
      categoryId: categoryId,
      templateId: templateId,
    );
    if (recordList.length < moduleRecords.length) {
      recordList.value = List<ModuleDetailRecord>.filled(
        moduleRecords.length,
        ModuleDetailRecord(
          itemList: [],
          itemId: 0,
          mainId: 0,
          templateId: 0,
          templateName: '',
          templateLink: '',
          templateLinkNew: '',
          categoryId: 0,
          sound: false,
          author: '',
          tiled: false,
          collectMark: false,
          templateDesc: '',
          imageStyle: '',
          useCount: 0,
        ),
      ).obs;
    }
    recordList[i] = model;

    if (itemListArray.length < moduleRecords.length) {
      itemListArray.value = List.generate(
        moduleRecords.length,
        (_) => <ItemList>[], // 每个元素都是一个空数组
      ).obs;
    }

    itemListArray[i] = model.itemList.toList();

    // 标记已加载，移除loading状态
    _loadedIndexes.add(i);
    _loadingIndexes.remove(i);

    // 切换到当前页
    _switchToPage(i);

    // 3. 如果是视频模板，预初始化该页的视频控制器
    final videoUrl = itemListArray[i][0].templateLink;
    if (videoUrl.contains('.mp4')) {
      _initVideoForIndex(i, videoUrl);
    }
  }

  /// 切换到第 i 页时，更新全局状态
  void _switchToPage(int i) {
    if (itemListArray.isEmpty ||
        i >= itemListArray.length ||
        itemListArray[i].isEmpty) return;

    final videoUrl = itemListArray[i][0].templateLink;
    final pageIsVideo = videoUrl.contains('.mp4');

    currentVideoUrl.value = videoUrl;
    isVideo.value = pageIsVideo;
    selectedPicIndex.value = 0;

    if (itemListArray[i][0].sourceType == 'TX_VIDEO_EFFECTS') {
      moduleMergeType = ModuleMergeType.tengXunYun;
      isMultiple.value = true;
      var extJson = jsonDecode(itemListArray[i][0].extJson ?? '');
      minPhotoNum.value = extJson['txVideoEffects']['imageCountMin'];
      maxPhotoNum.value = extJson['txVideoEffects']['imageCountMax'];
    } else if (itemListArray[i][0].sourceType == 'HS_IMAGE_CREATE') {
      moduleMergeType = ModuleMergeType.huoShan;
      isMultiple.value = true;
      var extJson = jsonDecode(itemListArray[i][0].extJson ?? '');
      minPhotoNum.value = extJson['imgCreate']['imageCountMin'];
      maxPhotoNum.value = extJson['imgCreate']['imageCountMax'];
    } else {
      moduleMergeType = ModuleMergeType.normal;
      isMultiple.value = false;
      minPhotoNum.value = 0;
      maxPhotoNum.value = 0;
    }

    // 切换视频：暂停旧的，播放新的
    _switchVideoToIndex(i);
  }

  /// 暂停所有视频，播放指定索引的视频
  void _switchVideoToIndex(int i) {
    // 暂停所有其他视频
    videoControllerMap.forEach((idx, vc) {
      if (idx != i) {
        vc.pause();
      }
    });

    if (videoControllerMap.containsKey(i)) {
      videoController = videoControllerMap[i];
      isHasInitVideo.value = true;
      if (videoController!.value.isInitialized) {
        videoController!.play();
      }
    } else {
      // 不是视频页，清空当前 videoController 引用
      if (!isVideoAtIndex(i)) {
        videoController = null;
        isHasInitVideo.value = false;
      }
    }
  }

  /// 为指定索引初始化视频控制器（带缓存）
  void _initVideoForIndex(int index, String url) {
    if (videoControllerMap.containsKey(index)) {
      // 已经初始化过，直接播放
      _switchVideoToIndex(index);
      return;
    }

    final vc = VideoPlayerController.networkUrl(Uri.parse(url));

    EasyLoading.show(status: '加载中...');
    Future.delayed(Duration(seconds: 5), () {
      EasyLoading.dismiss();
    });

    vc.initialize().then((value) {
      vc.setLooping(true);
      videoControllerMap[index] = vc;

      // 只有当前页才播放
      if (currentModuleIndex.value == index) {
        videoController = vc;
        isHasInitVideo.value = true;
        vc.play();
      }
      EasyLoading.dismiss();
    }).catchError((error) {
      EasyLoading.dismiss();
      EasyLoading.showError('视频加载失败');
    });
  }

  initVideoPlayer(String url) {
    if (!url.contains('.mp4')) {
      isVideo.value = false;
      return;
    }
    isVideo.value = true;
    // 使用索引化的视频初始化
    final idx = currentModuleIndex.value;
    _initVideoForIndex(idx, url);
  }

  /// 拿取本地存的数字形象照片
  getLocalUserPhotos() {
    localUserPhotos.value = UserPhotoRecordManager().get().reversed.toList();
    currentPhotoIdx.value = 0;
  }
  getLocalUserPhotosNoLimite() {
    localUserPhotosNoLimite.value = UserPhotoRecordManagerNoLimite().get().reversed.toList();
    currentPhotoIdx.value = 0;
  }

  delLocalUserPhotos(item) async {
    if (isNolimiteFace) {
      await UserPhotoRecordManagerNoLimite().delete(item);
    } else {
      await UserPhotoRecordManager().delete(item);
    }
    if (isNolimiteFace) {
      getLocalUserPhotosNoLimite();
    } else {
      getLocalUserPhotos();
    }
    BluTool.track('app_activity', {
      'activity_name': '素材详情页展示',
      'activity_state': '移除人脸图片',
      'object_string1': recordList[currentModuleIndex.value].templateName,
      'object_string2': recordList[currentModuleIndex.value].templateId
          .toString(),
      'object_string3':
          recordList[currentModuleIndex.value].sourceType == 'ImageFaceSwap'
          ? '图片'
          : '视频',
      'object_string4': recordList[currentModuleIndex.value].itemId.toString(),
      'object_string5': recordList[currentModuleIndex.value].mainId.toString(),
    });
  }

  Future<bool> getShowLoginStatus() async {
    final model = await ModuleDetailService().getShowLoginInfo();

    return model;
  }

  Future<bool> getMustBindStatus() async {
    final model = await ModuleDetailService().getMustBindInfo();

    return model;
  }

  Future<bool> getPhoneBindStatus() async {
    final model = await ModuleDetailService().getPhoneBindInfo();

    return model;
  }
}
