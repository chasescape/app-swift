import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final studentName = '林小宇'.obs;
  final grade = '三年级'.obs;
  final reminderEnabled = true.obs;
  final avatarBytes = Rxn<Uint8List>();
  final isPickingAvatar = false.obs;

  void updateStudent({required String name, required String gradeText}) {
    studentName.value = name.trim().isEmpty ? studentName.value : name.trim();
    grade.value = gradeText.trim().isEmpty ? grade.value : gradeText.trim();
  }

  void setReminder(bool value) {
    reminderEnabled.value = value;
  }

  Future<void> pickAvatar() async {
    if (isPickingAvatar.value) return;
    isPickingAvatar.value = true;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      if (file.size > 8 * 1024 * 1024) {
        Get.snackbar('图片过大', '请选择小于 8 MB 的图片');
        return;
      }
      if (file.bytes == null) {
        Get.snackbar('读取失败', '暂时无法读取这张图片，请换一张重试');
        return;
      }

      avatarBytes.value = file.bytes;
    } catch (_) {
      Get.snackbar('选择失败', '没有完成头像选择，请稍后重试');
    } finally {
      isPickingAvatar.value = false;
    }
  }

  void resetAvatar() {
    avatarBytes.value = null;
  }
}
