import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/crop/controller/image_crop_controller.dart';

class ImageCropBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImageCropController>(() => ImageCropController());
  }
}

