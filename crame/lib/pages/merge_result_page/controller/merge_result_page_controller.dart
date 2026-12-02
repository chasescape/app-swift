import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/merge_result_page/model/water_mask_model.dart';
import 'package:ttfluttersdk/pages/merge_result_page/service/merge_result_page_service.dart';
import 'package:ttfluttersdk/pages/module_detail/controller/module_detail_controller.dart';
import 'package:ttfluttersdk/pages/module_detail/model/module_template_detail_model.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_info.dart';
import 'package:video_player/video_player.dart';

class MergeResultPageController extends GetxController
    with GetSingleTickerProviderStateMixin {
  /// 当前页面要展示的 record
  final itemList = ItemList(
    itemId: 0,
    mainId: 0,
    templateId: 0,
    templateName: '',
    templateLink: '',
    categoryId: 0,
    display: false,
    sound: false,
    author: '',
    collectMark: false,
    templateDesc: '',
  ).obs;

  var isMultiple = false.obs;
  var digital1 = UserPhotoRecordInfo().obs;
  var digital2 = <UserPhotoRecordInfo>[].obs;

  var moduleMergeType = ModuleMergeType.normal;

  VideoPlayerController? videoController;
  var isHasInitVideo = false.obs;
  String currentVideoUrl = '';
  final cachedVideoAspectRatio = 0.0.obs;

  /// 进度圈
  AnimationController? progressCtrl;
  var progress = 0.0.obs;

  /// 预计等待时间
  var waitTime = 0.obs;

  /// 合成结果链接
  var mergeResultUrl = ''.obs;

  // 水印数据
  var wmObj = WmModel(open: false, wmUrl: '').obs;

  bool isDisposed = false;

  bool isMerging = false;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    getWaterMask();
    if (mergeResultUrl.value == '') {
      mergeResultUrl.value = "";
      progress.value = 0.0;
      progressCtrl = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 8),
      );
      // 0→0.99
      Tween<double>(begin: 0, end: 0.99).animate(progressCtrl!)
        ..addListener(() => progress.value = progressCtrl!.value)
        ..addStatusListener((s) {
          // if (s == AnimationStatus.completed) progressCtrl.dispose();
        });
      progressCtrl?.forward();
    }
    super.onReady();
  }

  @override
  void onClose() {
    progressCtrl?.dispose();
    if (isHasInitVideo.value) {
      videoController?.dispose();
      isHasInitVideo.value = false;
    }
    isDisposed = true;
    super.onClose();
  }

  getWaterMask() async {
    var model = await MergeResultPageService().getWaterMask();
    wmObj.value = model;
  }

  initVideoPlayer(String url) {
    if (isHasInitVideo.value && currentVideoUrl == url) {
      videoController?.play();
      return;
    }

    currentVideoUrl = url;
    if (!currentVideoUrl.contains('.mp4')) return;

    videoController?.pause();
    videoController?.dispose();
    isHasInitVideo.value = false;
    videoController = VideoPlayerController.networkUrl(
      Uri.parse(currentVideoUrl),
    );

    // 显示加载动画
    EasyLoading.show(status: '加载中...');
    Future.delayed(Duration(seconds: 5), () {
      EasyLoading.dismiss();
    });

    videoController
        ?.initialize()
        .then((value) {
          if (!isDisposed) {
            final ratio = videoController?.value.aspectRatio ?? 0;
            if (ratio > 0) {
              cachedVideoAspectRatio.value = ratio;
            }
            videoController?.setLooping(true);
            videoController?.play();
            isHasInitVideo.value = true;

            // 隐藏加载动画
            EasyLoading.dismiss();
          }
        })
        .catchError((error) {
          // 如果加载失败，隐藏加载动画并显示错误信息
          EasyLoading.dismiss();
          EasyLoading.showError('视频加载失败');
        });
  }

  String formatDuration(int seconds) {
    if (seconds < 0) {
      throw ArgumentError('Seconds must be non-negative');
    }

    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int remainingSeconds = seconds % 60;

    List<String> parts = [];

    if (hours > 0) {
      parts.add('$hours小时');
    }
    if (minutes > 0) {
      parts.add('$minutes分钟');
    }
    if (remainingSeconds > 0 || parts.isEmpty) {
      parts.add('$remainingSeconds秒');
    }

    return parts.join('');
  }
}
