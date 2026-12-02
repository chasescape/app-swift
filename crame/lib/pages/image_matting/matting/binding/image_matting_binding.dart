import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/matting/controller/image_matting_controller.dart';

class ImageMattingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImageMattingController>(() => ImageMattingController());
  }
}

