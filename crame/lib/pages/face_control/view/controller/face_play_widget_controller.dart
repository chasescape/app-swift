import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';

class FacePlayWidgetController extends GetxController {
  final List<String> selectColors = [
    '#FF0000',
    '#00FF00',
    '#0000FF',
    '#FFFF00',
    '#00FFFF',
    '#FF00FF',
    '#000000',
    '#FFFFFF',
    '#FFA500',
    '#800080',
    '#008000',
    '#000080',
    '#800000',
    '#008080',
    '#808000',
    '#800080',
  ];

  var selectIndex = 0.obs;

  var isBeignSelected = false.obs;

  @override
  void onReady() {
    super.onReady();
    selectIndex.value = 0;
  }

  @override
  void onInit() {
    super.onInit();
  }

  void cancel() {
     FaceControPageController controller = Get.find();
    controller.topImgeUrl.value = '';
    Get.back();
  }

  void confirm() {
    FaceControPageController controller = Get.find();
    controller.eveyFunctionConfirm();
    Get.back();
  }

  toggleSelect(int index) {
    selectIndex.value = index;
    isBeignSelected.value = true;

    final value = selectColors[index];

    // valur 转化成rgb
    final r = int.parse(value.substring(1, 3), radix: 16);
    final g = int.parse(value.substring(3, 5), radix: 16);
    final b = int.parse(value.substring(5, 7), radix: 16);
    print('r: $r, g: $g, b: $b');

    FaceControPageController controller = Get.find();
    controller.changeFacePlayResult(r, g, b);

  }
}
