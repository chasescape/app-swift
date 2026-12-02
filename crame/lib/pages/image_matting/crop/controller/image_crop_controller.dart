import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/native/image_picker_util.dart';

class ImageCropController extends GetxController {
  /// 原始图片URL
  late String imageUrl;

  /// 图片MD5
  late String photoMd5;

  /// 图片尺寸
  final imageSize = Size.zero.obs;

  /// 裁剪框位置和大小
  final cropRect = Rect.zero.obs;

  /// 最小裁剪框大小
  final double minCropSize = 100.0;

  /// 是否正在拖动
  final isDragging = false.obs;

  /// 是否正在缩放
  final isResizing = false.obs;

  /// 拖动起始点
  Offset dragStartPoint = Offset.zero;

  /// 裁剪框起始位置
  Rect cropStartRect = Rect.zero;

  /// 图片容器的key，用于截图
  final GlobalKey imageContainerKey = GlobalKey();

  /// 图片容器的大小和位置
  Size containerSize = Size.zero;
  Offset containerOffset = Offset.zero;

  @override
  void onInit() {
    super.onInit();
    imageUrl = Get.arguments?['photo'] ?? '';
    photoMd5 = Get.arguments?['photoMd5'] ?? '';
    debugPrint('ImageCropController: imageUrl=$imageUrl, photoMd5=$photoMd5');
  }

  /// 初始化裁剪框
  void initCropRect(Size containerSize, Size imageDisplaySize) {
    this.containerSize = containerSize;

    // 初始裁剪框为图片显示区域的80%
    final cropWidth = imageDisplaySize.width * 0.8;
    final cropHeight = imageDisplaySize.height * 0.8;

    // 居中显示
    final left = (containerSize.width - cropWidth) / 2;
    final top = (containerSize.height - cropHeight) / 2;

    cropRect.value = Rect.fromLTWH(left, top, cropWidth, cropHeight);
  }

  /// 开始拖动裁剪框
  void startDrag(Offset position) {
    isDragging.value = true;
    dragStartPoint = position;
    cropStartRect = cropRect.value;
  }

  /// 更新拖动位置
  void updateDrag(Offset position) {
    if (!isDragging.value) return;

    final delta = position - dragStartPoint;
    var newLeft = cropStartRect.left + delta.dx;
    var newTop = cropStartRect.top + delta.dy;

    // 边界检查
    newLeft = newLeft.clamp(0.0, containerSize.width - cropRect.value.width);
    newTop = newTop.clamp(0.0, containerSize.height - cropRect.value.height);

    cropRect.value = Rect.fromLTWH(
      newLeft,
      newTop,
      cropRect.value.width,
      cropRect.value.height,
    );
  }

  /// 结束拖动
  void endDrag() {
    isDragging.value = false;
  }

  /// 开始缩放（右下角拖拽）
  void startResize(Offset position) {
    isResizing.value = true;
    dragStartPoint = position;
    cropStartRect = cropRect.value;
  }

  /// 更新缩放
  void updateResize(Offset position) {
    if (!isResizing.value) return;

    final delta = position - dragStartPoint;
    var newWidth = cropStartRect.width + delta.dx;
    var newHeight = cropStartRect.height + delta.dy;

    // 最小尺寸限制
    newWidth = newWidth.clamp(minCropSize, containerSize.width - cropRect.value.left);
    newHeight = newHeight.clamp(minCropSize, containerSize.height - cropRect.value.top);

    cropRect.value = Rect.fromLTWH(
      cropRect.value.left,
      cropRect.value.top,
      newWidth,
      newHeight,
    );
  }

  /// 结束缩放
  void endResize() {
    isResizing.value = false;
  }

  /// 返回
  void onBackTap() {
    Get.back();
  }

  /// 继续（确认裁剪）
  Future<void> onContinueTap(
    GlobalKey repaintBoundaryKey,
    Rect displayImageRect,
  ) async {
    EasyLoading.show(status: '处理中...');

    try {
      // 获取裁剪区域相对于显示图片的比例
      final scaleX = 1.0;
      final scaleY = 1.0;

      // 计算裁剪区域相对于图片显示区域的位置
      final relativeCropRect = Rect.fromLTWH(
        (cropRect.value.left - displayImageRect.left) * scaleX,
        (cropRect.value.top - displayImageRect.top) * scaleY,
        cropRect.value.width * scaleX,
        cropRect.value.height * scaleY,
      );

      // 使用RepaintBoundary截图
      final boundary = repaintBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        EasyLoading.showError('裁剪失败');
        return;
      }

      // 获取完整图片
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        EasyLoading.showError('裁剪失败');
        return;
      }

      final fullImageBytes = byteData.buffer.asUint8List();

      // 解码图片进行裁剪
      final codec = await ui.instantiateImageCodec(fullImageBytes);
      final frame = await codec.getNextFrame();
      final fullImage = frame.image;

      // 计算实际裁剪区域（考虑pixelRatio）
      final pixelRatio = 3.0;
      final actualCropRect = Rect.fromLTWH(
        relativeCropRect.left * pixelRatio,
        relativeCropRect.top * pixelRatio,
        relativeCropRect.width * pixelRatio,
        relativeCropRect.height * pixelRatio,
      );

      // 确保裁剪区域在图片范围内
      final clampedRect = Rect.fromLTWH(
        actualCropRect.left.clamp(0.0, fullImage.width.toDouble()),
        actualCropRect.top.clamp(0.0, fullImage.height.toDouble()),
        actualCropRect.width.clamp(0.0, fullImage.width - actualCropRect.left),
        actualCropRect.height.clamp(0.0, fullImage.height - actualCropRect.top),
      );

      // 创建裁剪后的图片
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      canvas.drawImageRect(
        fullImage,
        clampedRect,
        Rect.fromLTWH(0, 0, clampedRect.width, clampedRect.height),
        Paint(),
      );

      final croppedPicture = recorder.endRecording();
      final croppedImage = await croppedPicture.toImage(
        clampedRect.width.toInt(),
        clampedRect.height.toInt(),
      );

      final croppedByteData =
          await croppedImage.toByteData(format: ui.ImageByteFormat.png);
      if (croppedByteData == null) {
        EasyLoading.showError('裁剪失败');
        return;
      }

      final croppedBytes = croppedByteData.buffer.asUint8List();

      // 保存到临时文件
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.png');
      await tempFile.writeAsBytes(croppedBytes);

      // 上传到阿里云
      final uploadedUrl =
          await ImagePickerUtil().uploadImageToAliyun(tempFile.path);

      EasyLoading.dismiss();

      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        EasyLoading.showError('上传失败');
        return;
      }

      // 跳转到抠图Loading页面
      Get.toNamed(
        RouteName.mattingLoadingPage,
        arguments: {
          'photo': uploadedUrl,
          'photoMd5': photoMd5,
          'originalPhoto': imageUrl,
        },
      );
    } catch (e) {
      EasyLoading.dismiss();
      debugPrint('裁剪失败: $e');
      EasyLoading.showError('处理失败');
    }
  }
}

