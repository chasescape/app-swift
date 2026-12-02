import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/model/beatuty_enum.dart';
import 'package:ttfluttersdk/pages/face_control/model/face_beau_model.dart';
import 'package:ttfluttersdk/pages/face_control/model/filter_process_model.dart';
import 'package:ttfluttersdk/pages/face_control/service/face_service.dart';
import 'package:ttfluttersdk/pages/face_control/service/local_image_service.dart';
import 'package:ttfluttersdk/pages/face_control/view/face_file_dialog_widget.dart';
import 'package:ttfluttersdk/pages/face_control/view/face_play_widget.dart';
import 'package:ttfluttersdk/pages/face_control/view/face_slider_dialog_widget.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';
import 'package:ttfluttersdk/util/image_saver.dart';
import 'package:ttfluttersdk/util/native/image_picker_util.dart';

/// 美颜模式枚举
enum BeautyMode {
  beauty, // 美颜
  adjust, // 调节
}

class FaceControPageController extends GetxController {
  // PageController用于切换两种状态
  PageController? _pageController;
  PageController get pageController {
    _pageController ??= PageController(initialPage: 0);
    return _pageController!;
  }

  final service = FaceService();
  final localImageService = LocalImageService();

  // 当前选中的模式，默认美颜
  final currentMode = BeautyMode.beauty.obs;

  /// 顶层图片的url
  var topImgeUrl = ''.obs;

  ///  弹框弹出时的临时的url
  var temTopImageUrl = ''.obs;

  /// 地图的url
  var bottomImgeUrl = ''.obs;

  var fixImageUrl = '';
  // 是否正在长按对比按钮
  var isLongPressing = false.obs;

  var source = '';

  /// 应用效果结果值
  var applyValue = '';

  /// 最终的类型标志
  var finalTypeFlag = 1;

  // 防抖Timer
  Timer? _debounceTimer;
  Timer? _localDebounceTimer;

  @override
  void onInit() {
    super.onInit();
    // 初始化 PageController
    // bottomImgeUrl.value = test_face_url;

    final index = Get.arguments['index'] ?? 0;
    final photo = Get.arguments['photo'] ?? '';
    final type = Get.arguments['type'] ?? '';
    source = Get.arguments['souce'] ?? '';
    print('source: $source');
    if (photo.isNotEmpty) {
      test_face_url = photo;
      bottomImgeUrl.value = photo;
      fixImageUrl = photo;
    }
    _pageController = PageController(initialPage: index);

    switchMode(index == 0 ? BeautyMode.beauty : BeautyMode.adjust);
    afterInit();
  }

  afterInit() async {
    final type = Get.arguments['type'] ?? '';
    await Future.delayed(const Duration(milliseconds: 1000));
    if (type == 'filter') {
      switchMode(BeautyMode.adjust);
      clickBeautyItem(1);
    }
  }

  /// 切换模式
  void switchMode(BeautyMode mode) {
    if (currentMode.value != mode) {
      currentMode.value = mode;
      final index = mode == BeautyMode.beauty ? 0 : 1;

      TraceProcess.beautyAciton(2, 1, index == 0 ? 'ai美颜' : '调节', source);

      if (_pageController != null && _pageController!.hasClients) {
        _pageController!.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  void onClose() {
    _pageController?.dispose();
    _debounceTimer?.cancel();
    _localDebounceTimer?.cancel();
    localImageService.clearCache();
    super.onClose();
  }

  /// 防抖调用美颜接口  单个
  void _debounceFaceBeauty({
    required String url,
    required BeatutyEnum enumType,
    required int value,
    Duration duration = const Duration(milliseconds: 800),
  }) async {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, () async {
      if (!mlIsVip) {
        await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
        if (!mlIsVip) {
          return;
        }
      }

      EasyLoading.show();
      final re = await service.faceBeauty(
        url: url,
        enumType: enumType,
        value: value,
      );
      if (re.isNotEmpty) {
        changeTopImageUrl(re);
      }
      EasyLoading.dismiss();
    });
  }

  void _debounceCompleteFaceBeauty({
    required String url,
    required FaceBeauModel model,
    required int value,
    Duration duration = const Duration(milliseconds: 800),
  }) async {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, () async {
      if (!mlIsVip) {
        await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
        if (!mlIsVip) {
          return;
        }
      }
      EasyLoading.show();
      final re = await service.completeFaceBeauty(url, model);
      if (re.isNotEmpty) {
        changeTopImageUrl(re);
      }
      EasyLoading.dismiss();
    });
  }

  /// 防抖调用本地图片处理接口（亮度/对比度/饱和度）
  void _debounceLocalAdjust({
    required String url,
    required AdjustType type,
    required int value,
    Duration duration = const Duration(milliseconds: 50),
  }) async {
    _localDebounceTimer?.cancel();
    _localDebounceTimer = Timer(duration, () async {
      if (!mlIsVip) {
        await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
        if (!mlIsVip) {
          return;
        }
      }
      EasyLoading.show();
      final result = await localImageService.adjustImage(
        url: url,
        type: type,
        value: value,
      );
      if (result.isNotEmpty) {
        // 本地文件路径，需要添加 file:// 前缀
        changeTopImageUrl(result);
      }
      EasyLoading.dismiss();
    });
  }

  /// 保存按钮点击
  void onSaveTap() async {
    print('onSaveTap');
    TraceProcess.beautyAciton(6, finalTypeFlag, applyValue, source);
    print('bottomImgeUrl.value: ${bottomImgeUrl.value}');
    await ImageSaver.saveImage(bottomImgeUrl.value);
  }

  /// 返回按钮点击
  void onBackTap() {
    TraceProcess.beautyAciton(7, finalTypeFlag, applyValue, source);
    Get.back();
  }

  /// 恢复按钮点击
  void onRecoverTap() {
    print('onRecoverTap');

    topImgeUrl.value = '';
    bottomImgeUrl.value = test_face_url;
  }

  /// 对比按钮点击
  void onBiTap() {
    print('onBiTap');
  }

  /// 长按开始 - 显示原图（bottomImgeUrl）
  void onBiLongPressStart() {
    if (topImgeUrl.value.isNotEmpty) {
      isLongPressing.value = true;
    }
  }

  /// 长按结束 - 恢复显示处理后的图片（topImgeUrl）
  void onBiLongPressEnd() {
    isLongPressing.value = false;
  }

  /// 点击Iitem
  void clickBeautyItem(int index) {
    temTopImageUrl.value = topImgeUrl.value;
    if (currentMode.value == BeautyMode.beauty) {
      debugPrint('clickBeautyItem $index');

      switch (index) {
        case 0:
          print('点击ai美颜');
          TraceProcess.beautyAciton(3, 1, '', source);
          onAIBeautyClick();
          break;
        case 1:
          print('点击美白');
          TraceProcess.beautyAciton(3, 2, '', source);

          onSliderItemClick(BeatutyEnum.white);
          break;
        case 2:
          print('点击磨皮');
          TraceProcess.beautyAciton(3, 3, '', source);

          onSliderItemClick(BeatutyEnum.skinSmooth);
          break;
        case 3:
          print('点击瘦脸');
          TraceProcess.beautyAciton(3, 4, '', source);

          onSliderItemClick(BeatutyEnum.slimFace);
          break;
        case 4:
          print('点击美妆');
          TraceProcess.beautyAciton(3, 5, '', source);

          onPlayTap();
          break;
      }
      return;
    }

    if (currentMode.value == BeautyMode.adjust) {
      debugPrint('clickAdjustItem $index');

      switch (index) {
        case 0:
          print('随机调节');

          // 2-4随机一个
          final randomIndex = Random().nextInt(3) + 2;
          clickBeautyItem(randomIndex);

          break;
        case 1:
          print('滤镜');
          TraceProcess.beautyAciton(3, 6, '', source);

          onFilterItemClick();
          break;
        case 2:
          print('亮度');
          TraceProcess.beautyAciton(3, 7, '', source);

          onLocalAdjustItemClick(AdjustType.brightness, '亮度');
          break;
        case 3:
          print('对比度');
          TraceProcess.beautyAciton(3, 8, '', source);

          onLocalAdjustItemClick(AdjustType.contrast, '对比度');
          break;
        case 4:
          print('饱和度');
          TraceProcess.beautyAciton(3, 9, '', source);

          onLocalAdjustItemClick(AdjustType.saturation, '饱和度');
          break;
      }
      return;
    }

    return;
  }

  /// 滤镜结果
  void changeFilterResult(FilterProcessModel model) async {
    TraceProcess.beautyAciton(
      4,
      6,
      'filterType:${model.filterType}_filterDegree:${model.filterDegree}name:${model.name}',
      source,
    );
    applyValue =
        'filterType:${model.filterType}_filterDegree:${model.filterDegree}name:${model.name}';
    if (!mlIsVip) {
      await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
      if (!mlIsVip) {
        return;
      }
    }
    EasyLoading.show();
    final re1 = await service.filterResult(
      url: bottomImgeUrl.value,
      filterType: model.filterType,
      filterDegree: model.filterDegree,
    );
    if (re1.isNotEmpty) {
      changeTopImageUrl(re1);
    }
    EasyLoading.dismiss();
  }

  /// 美颜
  void changeAIBeautyResult(FaceBeauModel model) async {
    applyValue = model.bluValue;
    TraceProcess.beautyAciton(4, 1, model.bluValue, source);
    if (!mlIsVip) {
      await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
      if (!mlIsVip) {
        return;
      }
    }
    print('changeAIBeautyResult model: $model');
    EasyLoading.show();
    final re1 = await service.completeFaceBeauty(bottomImgeUrl.value, model);
    if (re1.isNotEmpty) {
      changeTopImageUrl(re1);
    }
    EasyLoading.dismiss();
  }

  /// 唇色结果
  void changeFacePlayResult(int r, int g, int b) async {
    applyValue = 'r:${r}_g:${g}_b:${b}';
    TraceProcess.beautyAciton(4, 5, 'r:${r}_g:${g}_b:${b}', source);
    if (!mlIsVip) {
      await SubTool.toSubPage(SubTransModel(fromPostion: '美颜'));
      if (!mlIsVip) {
        return;
      }
    }
    EasyLoading.show();
    final re1 = await service.facePlay(
      url: bottomImgeUrl.value,
      r: r,
      g: g,
      b: b,
    );
    EasyLoading.dismiss();
    if (re1.isNotEmpty) {
      changeTopImageUrl(re1);
    }
  }

  /// 各功能点击确定
  void eveyFunctionConfirm({int typeFlag = 1}) async {
    // flutter: eveyFunctionConfirm topImgeUrl: /var/mobile/Containers/Data/Application/0AD07763-20DA-4B99-B90F-30B1A5A5B7C6/Library/Caches/brightness_39_1767083328785.jpg
  finalTypeFlag = typeFlag;
    TraceProcess.beautyAciton(5, typeFlag, applyValue, source);
    print('eveyFunctionConfirm topImgeUrl: ${topImgeUrl.value}');
    if (topImgeUrl.value.isNotEmpty) {
      if (topImgeUrl.value.contains('/var/mobile/')) {
        /// 要重新上传阿里云获取url
        final newUrl = await ImagePickerUtil().uploadImageToAliyun(
          topImgeUrl.value,
        );
        print('newUrl: $newUrl');
        if (newUrl != null && newUrl.isNotEmpty) {
          bottomImgeUrl.value = newUrl;
        }
      } else {
        bottomImgeUrl.value = topImgeUrl.value;
      }
    }
  }

  void changeTopImageUrl(String url) {
    print('changeTopImageUrl url: $url');
    if (url.isNotEmpty) {
      topImgeUrl.value = url;
    }
  }

  /// 对话框取消执行 弹出框取消执行
  void dialogCancelExecute() {
    print('dialogCancelExecute temTopImageUrl: ${temTopImageUrl.value}');
    topImgeUrl.value = temTopImageUrl.value;
  }

  @override
  void onReady() {
    super.onReady();
  }
}

extension on FaceControPageController {
  /// 滤镜按钮点击
  void onFilterItemClick() async {
    await Get.dialog(
      useSafeArea: false,
      FaceFileDialogWidget(filterSelectType: FilterSelectType.filter),
      barrierDismissible: true,
      barrierColor: Colors.transparent,
    );

    // if (result != null && result['model'] != null && result['index'] != null) {
    //   final model = result['model'];
    //   final index = result['index'];
    //   if (model is FilterProcessModel) {
    //     changeFilterResult(model);
    //   }
    // }
  }

  onAIBeautyClick() async {
    await Get.dialog(
      useSafeArea: false,
      FaceFileDialogWidget(filterSelectType: FilterSelectType.faceBeau),
      barrierDismissible: true,
      barrierColor: Colors.transparent,
    );
  }

  /// 美白 磨皮  瘦脸
  onSliderItemClick(BeatutyEnum enumType) {
    var typeflag = 1;
    typeflag = enumType == BeatutyEnum.white
        ? 2
        : enumType == BeatutyEnum.skinSmooth
        ? 3
        : enumType == BeatutyEnum.slimFace
        ? 4
        : 5;
    Get.dialog(
      useSafeArea: false,
      FaceSliderDialogWidget(
        title: enumType.name,
        typeFlag: typeflag,
        onProgressChange: (value) {
          print('on mina Controller $value');

          /// 使用防抖调用，1.5秒内只执行最后一次
          TraceProcess.beautyAciton(4, typeflag, value.toString(), source);

          _debounceFaceBeauty(
            url: bottomImgeUrl.value,
            enumType: enumType,
            value: value.toInt(),
          );
        },
      ),

      barrierDismissible: true,
      barrierColor: Colors.transparent,
    );
  }

  /// 唇色按钮点击
  onPlayTap() async {
    await Get.dialog(
      useSafeArea: false,
      FaceFileDialogWidget(filterSelectType: FilterSelectType.mouthColor),
      barrierDismissible: true,
      barrierColor: Colors.transparent,
    );
  }

  /// 本地调节按钮点击（亮度/对比度/饱和度）
  onLocalAdjustItemClick(AdjustType type, String title) {
    // 清除之前的缓存
    localImageService.clearCache();
    var typeflag = 1;
    typeflag = type == AdjustType.brightness
        ? 7
        : type == AdjustType.contrast
        ? 8
        : type == AdjustType.saturation
        ? 9
        : 7;

    Get.dialog(
      useSafeArea: false,
      FaceSliderDialogWidget(
        title: title,
        typeFlag: typeflag,
        onProgressChange: (value) {
          print('on local adjust $title: $value');

          TraceProcess.beautyAciton(4, typeflag, value.toString(), source);

          /// 使用防抖调用，500ms内只执行最后一次
          _debounceLocalAdjust(
            url: bottomImgeUrl.value,
            type: type,
            value: value.toInt(),
          );
        },
      ),
      barrierDismissible: true,
      barrierColor: Colors.transparent,
    );
  }
}
