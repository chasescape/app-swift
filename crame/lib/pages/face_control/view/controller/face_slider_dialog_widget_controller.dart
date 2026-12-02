import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';

class FaceSliderDialogWidgetController extends GetxController {
  // 当前进度值，范围0-100
  final progress = 0.0.obs;

  int typeFlag;

  FaceSliderDialogWidgetController({required this.typeFlag});


  @override
  void onInit() {
    super.onInit();
  }

  /// 取消
  void cancel() {
    FaceControPageController controller = Get.find();
    controller.dialogCancelExecute();
    Get.delete<FaceSliderDialogWidgetController>();
    Get.back();
  }

  /// 确认
  void confirm() {
    FaceControPageController controller = Get.find();
    controller.eveyFunctionConfirm(typeFlag: typeFlag);
    Get.delete<FaceSliderDialogWidgetController>();
    Get.back();
  }

  /// 更新进度值
  void updateProgress(double value) {
    progress.value = value.clamp(0.0, 100.0);

    print('updateProgress $value');
  }
}
