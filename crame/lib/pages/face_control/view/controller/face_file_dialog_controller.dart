import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';
import 'package:ttfluttersdk/pages/face_control/model/beatuty_enum.dart';
import 'package:ttfluttersdk/pages/face_control/model/face_beau_model.dart';
import 'package:ttfluttersdk/pages/face_control/model/filter_process_model.dart';
import 'package:ttfluttersdk/pages/face_control/model/mouth_color_model.dart';

class FaceFileDialogWidgetController extends GetxController {
  final FilterSelectType filterSelectType;

  FaceFileDialogWidgetController({required this.filterSelectType});

  // 当前选中的滤镜索引，默认选中第一项（原图）
  final selectedIndex = 0.obs;

  // 滤镜列表数据（第一项是原图，后面是滤镜）
  var filterList = FilterProcessModel.getFilterProcessList().obs;

  var faceBuityList = FaceBeauModel.getFaceBeauList().obs;

  var mouthColorList = MouthColorModel.getMouthColorList().obs;

  /// 是否操作过
  var isOpertionedItem = false.obs;

  /// 埋点需要
  var typeFlg = 1;

  @override
  void onInit() {
    super.onInit();
    if (filterSelectType == FilterSelectType.filter) {
      filterList.value = FilterProcessModel.getFilterProcessList();
    } else if (filterSelectType == FilterSelectType.faceBeau) {
      faceBuityList.value = FaceBeauModel.getFaceBeauList();
    } else if (filterSelectType == FilterSelectType.mouthColor) {
      mouthColorList.value = MouthColorModel.getMouthColorList();
    }
  }

  /// 选择滤镜
  /// [index] 从0开始，对应filterList中除了原图之外的滤镜索引
  void selectFilter(int index) {
    selectedIndex.value = index;
    print('selectFilter $index');
    isOpertionedItem.value = true;
    FaceControPageController controller = Get.find();

    if (filterSelectType == FilterSelectType.filter) {
      final model = filterList[index];
      controller.changeFilterResult(model);
      typeFlg = 6;
    } else if (filterSelectType == FilterSelectType.faceBeau) {
      final model = faceBuityList[index];
      controller.changeAIBeautyResult(model);
      typeFlg = 1;
    } else if (filterSelectType == FilterSelectType.mouthColor) {
      final model = mouthColorList[index];
      final r = int.parse(model.color.substring(1, 3), radix: 16);
      final g = int.parse(model.color.substring(3, 5), radix: 16);
      final b = int.parse(model.color.substring(5, 7), radix: 16);
      print('r: $r, g: $g, b: $b');
      typeFlg = 5;

      controller.changeFacePlayResult(r, g, b);
    }
  }

  /// 确认选择
  void confirm() {
    if (isOpertionedItem.value) {
      FaceControPageController controller = Get.find();

      controller.eveyFunctionConfirm(typeFlag: typeFlg);
      final model = filterSelectType == FilterSelectType.filter
          ? filterList[selectedIndex.value]
          : filterSelectType == FilterSelectType.faceBeau
          ? faceBuityList[selectedIndex.value]
          : mouthColorList[selectedIndex.value];
      _deleteAndBack(result: {'model': model, 'index': selectedIndex.value});
    } else {
      _deleteAndBack();
    }
  }

  imageName(int index) {
    if (filterSelectType == FilterSelectType.filter) {
      return filterList[index].imageName;
    } else if (filterSelectType == FilterSelectType.faceBeau) {
      return faceBuityList[index].imageName;
    } else if (filterSelectType == FilterSelectType.mouthColor) {
      return mouthColorList[index].imageName;
    }
  }

  dataLength() {
    if (filterSelectType == FilterSelectType.filter) {
      return filterList.length;
    } else if (filterSelectType == FilterSelectType.faceBeau) {
      return faceBuityList.length;
    } else if (filterSelectType == FilterSelectType.mouthColor) {
      return mouthColorList.length;
    }
  }

  subTitleName(int index) {
    if (filterSelectType == FilterSelectType.filter) {
      return filterList[index].name;
    } else if (filterSelectType == FilterSelectType.faceBeau) {
      return faceBuityList[index].name;
    } else if (filterSelectType == FilterSelectType.mouthColor) {
      return mouthColorList[index].name;
    }
  }

  /// 取消/返回
  void cancel() {
    FaceControPageController controller = Get.find();
    controller.dialogCancelExecute();
    _deleteAndBack();
  }

  /// 删除 controller 并返回
  void _deleteAndBack({Map<String, dynamic>? result}) {
    Get.delete<FaceFileDialogWidgetController>();
    Get.back(result: result);
  }

  /// 显示出原图
  originClick() {
    FaceControPageController controller = Get.find();
    controller.temTopImageUrl.value = '';
    controller.topImgeUrl.value = '';
    controller.bottomImgeUrl.value = controller.fixImageUrl;
    isOpertionedItem.value = false;
  }
}
