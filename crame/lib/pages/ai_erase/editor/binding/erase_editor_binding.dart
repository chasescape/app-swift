import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/ai_erase/editor/controller/erase_editor_controller.dart';

class EraseEditorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EraseEditorController>(() => EraseEditorController());
  }
}

