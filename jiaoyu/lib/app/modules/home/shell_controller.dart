import 'package:get/get.dart';

import '../../data/subject.dart';
import '../practice/practice_controller.dart';

class ShellController extends GetxController {
  final tabIndex = 0.obs;
  final selectedSubject = Subject.math.obs;

  void switchTab(int index) {
    tabIndex.value = index;
  }

  void openPractice(Subject subject) {
    selectedSubject.value = subject;
    if (Get.isRegistered<PracticeController>()) {
      Get.find<PracticeController>().selectSubject(subject);
    }
    tabIndex.value = 1;
  }
}
