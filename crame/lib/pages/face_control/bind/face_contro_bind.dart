import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';

class FaceControPageBinding implements Bindings {
@override
void dependencies() {
  Get.lazyPut<FaceControPageController>(() => FaceControPageController());
  }
}