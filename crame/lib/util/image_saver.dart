import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageSaver {
  static Future<void> saveImage(dynamic imagePath) async {
    // 检查权限
    final permissionStatus = await Permission.photos.request();

    if (!permissionStatus.isGranted) {
      Get.snackbar("权限被拒绝", "需要相册权限才能继续", duration: const Duration(seconds: 5));
      return;
    }
    EasyLoading.show(status: '保存中，请耐心等待～');

    // 获取图片文件
    Uint8List? imageBytes;
    if (imagePath is String && imagePath.startsWith('http')) {
      // 如果是网络图片，下载图片
      final response = await Dio().get(
        imagePath,
        options: Options(responseType: ResponseType.bytes), // 关键：指定返回字节数据
      );
      imageBytes = response.data;
    } else if (imagePath is String) {
      // 如果是本地文件路径
      final imageFile = File(imagePath);
      if (await imageFile.exists()) {
        imageBytes = await imageFile.readAsBytes();
      } else {
        EasyLoading.dismiss();
        EasyLoading.showError("保存出错了!");
        return;
      }
    } else if (imagePath is File) {
      // 如果是 File 对象
      if (await imagePath.exists()) {
        imageBytes = await imagePath.readAsBytes();
      } else {
        EasyLoading.dismiss();
        EasyLoading.showError("保存出错了!");
      }
    } else if (imagePath is Uint8List) {
      imageBytes = imagePath;
    } else {
      EasyLoading.dismiss();
      EasyLoading.showError("保存出错了!");
    }

    // 保存图片到相册
    if (imageBytes != null) {
      // 保存图片到相册
      final result = await ImageGallerySaver.saveImage(
        Uint8List.fromList(imageBytes),
      );
      EasyLoading.dismiss();
      if (result['isSuccess']) {
        EasyLoading.showSuccess("保存成功，图片已保存到相册");
      } else {
        EasyLoading.showError("保存失败，图片保存到相册失败");
      }
    } else {
      EasyLoading.dismiss();
      EasyLoading.showError("保存失败，无法获取图片数据");
    }
  }
}
