import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:ttfluttersdk/pages/sub/model/sub_trans_model.dart';
import 'package:ttfluttersdk/pages/sub/sub_tool/sub_tool.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/aliyun_oss/oss_handle.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/const_calcute.dart';

/// 擦除模式
enum EraseMode {
  ai, // AI模式
  manual, // 手动模式
}

/// 绘制工具类型
enum DrawToolType {
  brush, // 画笔
  eraser, // 橡皮擦
}

/// 绘制路径数据
class DrawPath {
  final List<Offset> points;
  final double strokeWidth;
  final DrawToolType toolType;

  DrawPath({
    required this.points,
    required this.strokeWidth,
    required this.toolType,
  });
}

class EraseEditorController extends GetxController {
  /// 原始图片URL
  late String imageUrl;

  /// 图片MD5
  late String photoMd5;

  /// 当前模式
  final currentMode = EraseMode.manual.obs;


  String get applyValue {
    return currentMode.value == EraseMode.manual ? 'manual擦除' : 'ai擦除';
  }

  /// 当前工具
  final currentTool = DrawToolType.brush.obs;

  /// 笔触宽度 (1-100)
  final strokeWidth = 30.0.obs;

  /// 绘制路径列表
  final drawPaths = <DrawPath>[].obs;

  /// 撤销的路径列表（用于重做）
  final undonePaths = <DrawPath>[].obs;

  /// 当前正在绘制的点
  final currentPoints = <Offset>[].obs;

  /// 是否显示提示
  final showTip = true.obs;

  /// 是否正在绘制（触摸中）
  final isDrawing = false.obs;

  /// 是否显示笔触大小指示器（调整slider时显示）
  final showStrokeSizeIndicator = false.obs;

  /// 当前触摸位置（用于显示笔触圆环）
  final currentTouchPosition = Rx<Offset?>(null);

  /// 隐藏笔触指示器的定时器
  Timer? _hideStrokeIndicatorTimer;

  /// 图片容器Key
  final GlobalKey imageContainerKey = GlobalKey();

  /// 绘制区域Key
  final GlobalKey drawAreaKey = GlobalKey();

  /// 合成图片Key（带擦除标记）
  final GlobalKey compositeKey = GlobalKey();

  /// 是否正在处理
  final isProcessing = false.obs;

  

  @override
  void onInit() {
    super.onInit();
    imageUrl = Get.arguments?['photo'] ?? '';
    photoMd5 = Get.arguments?['photoMd5'] ?? '';
    debugPrint('EraseEditorController: imageUrl=$imageUrl, photoMd5=$photoMd5');
  }

  @override
  void onClose() {
    _hideStrokeIndicatorTimer?.cancel();
    super.onClose();
  }

  /// 返回
  void onBackTap() {
    Get.back();
  }

  /// 切换模式
  void switchMode(EraseMode mode) {
    currentMode.value = mode;
  }

  /// 切换工具
  void switchTool(DrawToolType tool) {
    currentTool.value = tool;
  }

  /// 更新笔触宽度
  void updateStrokeWidth(double value) {
    strokeWidth.value = value;
    // 显示笔触大小指示器
    _showStrokeSizeIndicator();
  }

  /// 显示笔触大小指示器，延迟后消失
  void _showStrokeSizeIndicator() {
    showStrokeSizeIndicator.value = true;
    _hideStrokeIndicatorTimer?.cancel();
    _hideStrokeIndicatorTimer = Timer(const Duration(milliseconds: 1500), () {
      showStrokeSizeIndicator.value = false;
    });
  }

  /// 开始绘制
  void startDraw(Offset point) {
    isDrawing.value = true;
    currentTouchPosition.value = point;
    currentPoints.clear();
    currentPoints.add(point);
    // 清空重做列表
    undonePaths.clear();
  }

  /// 更新绘制
  void updateDraw(Offset point) {
    currentTouchPosition.value = point;
    currentPoints.add(point);
  }

  /// 结束绘制
  void endDraw() {
    isDrawing.value = false;
    currentTouchPosition.value = null;
    if (currentPoints.isNotEmpty) {
      drawPaths.add(DrawPath(
        points: List.from(currentPoints),
        strokeWidth: strokeWidth.value,
        toolType: currentTool.value,
      ));
      currentPoints.clear();
    }
  }

  /// 撤销
  void undo() {
    if (drawPaths.isNotEmpty) {
      final lastPath = drawPaths.removeLast();
      undonePaths.add(lastPath);
      // 触发响应式更新
      drawPaths.refresh();
      undonePaths.refresh();
    }
  }

  /// 重做
  void redo() {
    if (undonePaths.isNotEmpty) {
      final lastUndone = undonePaths.removeLast();
      drawPaths.add(lastUndone);
      // 触发响应式更新
      drawPaths.refresh();
      undonePaths.refresh();
    }
  }

  /// 清除所有涂抹区域
  void clearAll() {
    if (drawPaths.isNotEmpty) {
      drawPaths.clear();
      undonePaths.clear();
      currentPoints.clear();
      drawPaths.refresh();
      undonePaths.refresh();
    }
  }

  /// 隐藏提示
  void hideTip() {
    showTip.value = false;
  }

  /// 是否可以撤销（响应式）
  bool get canUndo => drawPaths.isNotEmpty;

  /// 是否可以重做（响应式）
  bool get canRedo => undonePaths.isNotEmpty;

  /// 是否有绘制内容
  bool get hasDrawing => drawPaths.isNotEmpty;

  /// 是否可以清除
  bool get canClear => drawPaths.isNotEmpty;

  /// 开始修复
  Future<void> startRepair() async {
    if (!hasDrawing) {
      EasyLoading.showToast('请先涂抹需要修复的区域');
      return;
    }

    if (isProcessing.value) return;
    isProcessing.value = true;

    if (!mlIsVip) {
      await SubTool.toSubPage(SubTransModel(fromPostion: 'AI擦除'));
      if (!mlIsVip) {
        return;
      }
    }

    EasyLoading.show(status: '处理中...');

    try {
      if (currentMode.value == EraseMode.ai) {
        await _startAiRepair();
        TraceProcess.beautyAciton(5, 12, applyValue, '首页擦除');
      } else {
        await _startManualRepair();
        TraceProcess.beautyAciton(5, 12, applyValue, '首页擦除');
      }
    } catch (e) {
      EasyLoading.dismiss();
      debugPrint('处理失败: $e');
      EasyLoading.showError('处理失败');
      isProcessing.value = false;
    }
  }

  /// AI 修复（调用接口）
  Future<void> _startAiRepair() async {
    try {
      // 检查是否有绘制数据
      if (drawPaths.isEmpty && currentPoints.isEmpty) {
        EasyLoading.showError('请先涂抹需要修复的区域');
        isProcessing.value = false;
        return;
      }

      // 1. 获取原始图片
      Uint8List originalImageBytes;
      if (imageUrl.startsWith('http')) {
        final dio = Dio();
        final response = await dio.get<List<int>>(
          imageUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        originalImageBytes = Uint8List.fromList(response.data!);
      } else {
        final file = File(imageUrl);
        originalImageBytes = await file.readAsBytes();
      }

      // 解码原始图片
      final originalImage = _decodeImage(originalImageBytes);

      // 2. 获取涂抹数据（遮罩图）
      final mask = await _getDrawingMask();
      debugPrint('遮罩图尺寸: ${mask.width}x${mask.height}, 通道数: ${mask.numChannels}');
      debugPrint('原始图尺寸: ${originalImage.width}x${originalImage.height}');

      // 保存遮罩图到临时文件（用于调试）
      try {
        final tempDir = await getTemporaryDirectory();
        final maskFile = File('${tempDir.path}/mask_debug_${DateTime.now().millisecondsSinceEpoch}.png');
        await maskFile.writeAsBytes(img.encodePng(mask));
        debugPrint('遮罩图已保存到: ${maskFile.path}');
      } catch (e) {
        debugPrint('保存遮罩图失败: $e');
      }

      // 3. 应用擦除效果
      final processedImage = _applyEraseEffect(originalImage, mask);
      debugPrint('处理后图片尺寸: ${processedImage.width}x${processedImage.height}, 通道数: ${processedImage.numChannels}');

      // 4. 保存结果
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/erase_shade_${DateTime.now().millisecondsSinceEpoch}.png');
      await tempFile.writeAsBytes(img.encodePng(processedImage));

      // 5. 上传到OSS（确保有alpha通道）
      final shadeImageUrl = await _uploadToOSS(tempFile.path);
      debugPrint('shadeImageUrl: $shadeImageUrl');
      EasyLoading.dismiss();

      if (shadeImageUrl == null || shadeImageUrl.isEmpty) {
        EasyLoading.showError('上传失败');
        isProcessing.value = false;
        return;
      }

      isProcessing.value = false;

      // 6. 跳转到Loading页面
      Get.toNamed(
        RouteName.eraseLoadingPage,
        arguments: {
          'photo': imageUrl,
          'photoMd5': photoMd5,
          'shadeImageUrl': shadeImageUrl,
          'applyValue': applyValue,
        },
      );
    } catch (e) {
      debugPrint('_startAiRepair 错误: $e');
      EasyLoading.showError('处理失败: $e');
      isProcessing.value = false;
    }
  }

  /// 解码图片（辅助方法）
  static img.Image _decodeImage(Uint8List data) => img.decodeImage(data)!;

  /// 在遮罩图上绘制白色路径
  void _drawWhitePathOnMask(
    img.Image mask,
    List<Offset> points,
    double strokeWidth,
  ) {
    if (points.isEmpty) return;

    final radius = (strokeWidth / 2).round().clamp(1, 1000);

    // 绘制路径
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final x = point.dx.round().clamp(0, mask.width - 1);
      final y = point.dy.round().clamp(0, mask.height - 1);

      // 绘制白色圆形
      _drawWhiteCircle(mask, x, y, radius);

      // 连接相邻点
      if (i > 0) {
        final prevPoint = points[i - 1];
        final x0 = prevPoint.dx.round().clamp(0, mask.width - 1);
        final y0 = prevPoint.dy.round().clamp(0, mask.height - 1);
        _drawWhiteLine(mask, x0, y0, x, y, radius);
      }
    }
  }

  /// 在遮罩图上绘制白色圆形
  void _drawWhiteCircle(img.Image mask, int centerX, int centerY, int radius) {
    for (int dy = -radius; dy <= radius; dy++) {
      for (int dx = -radius; dx <= radius; dx++) {
        final distance = (dx * dx + dy * dy).toDouble();
        if (distance <= radius * radius) {
          final px = (centerX + dx).clamp(0, mask.width - 1);
          final py = (centerY + dy).clamp(0, mask.height - 1);
          // 设置为白色（RGBA: 255, 255, 255, 255）- 不透明白色
          mask.setPixelRgba(px, py, 255, 255, 255, 255);
        }
      }
    }
  }

  /// 在遮罩图上绘制白色线条
  void _drawWhiteLine(
    img.Image mask,
    int x0,
    int y0,
    int x1,
    int y1,
    int radius,
  ) {
    final dx = x1 - x0;
    final dy = y1 - y0;
    final distance = math.sqrt(dx * dx + dy * dy);
    final steps = distance.round().clamp(1, 1000);

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = (x0 + dx * t).round();
      final y = (y0 + dy * t).round();
      _drawWhiteCircle(mask, x, y, radius);
    }
  }

  /// 获取用户绘制的涂抹数据（作为遮罩）
  Future<img.Image> _getDrawingMask() async {
    // 获取绘制区域的实际尺寸
    final renderBox = compositeKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      throw Exception('无法获取绘制区域尺寸');
    }
    final displaySize = renderBox.size;

    // 创建与显示尺寸相同的遮罩图
    final mask = img.Image(
      width: displaySize.width.round(),
      height: displaySize.height.round(),
      numChannels: 4, // 确保使用 RGBA 格式
    );
    // 填充黑色背景 (RGBA: 0, 0, 0, 255) - 不透明黑色
    img.fill(mask, color: img.ColorRgba8(0, 0, 0, 255));

    // 在遮罩图上绘制白色路径（表示涂抹区域）
    int pathCount = 0;
    for (final drawPath in drawPaths) {
      if (drawPath.toolType == DrawToolType.brush) {
        _drawWhitePathOnMask(mask, drawPath.points, drawPath.strokeWidth);
        pathCount++;
      }
    }

    // 处理当前正在绘制的路径
    if (currentPoints.isNotEmpty && currentTool.value == DrawToolType.brush) {
      _drawWhitePathOnMask(mask, currentPoints, strokeWidth.value);
      pathCount++;
    }

    debugPrint('遮罩图生成: 尺寸=${mask.width}x${mask.height}, 路径数=$pathCount, 总路径数=${drawPaths.length}');

    return mask;
  }



  /// 将涂抹区域应用到原始图片（真正擦除）- 参考代码逻辑
  img.Image _applyEraseEffect(img.Image original, img.Image mask) {
    // 先将遮罩图缩放到原始图尺寸
    final resizedMask = img.copyResize(
      mask,
      width: original.width,
      height: original.height,
    );
    debugPrint('缩放后遮罩图尺寸: ${resizedMask.width}x${resizedMask.height}, 通道数: ${resizedMask.numChannels}');

    // 将原始图转换为支持 alpha 通道的格式（RGBA，4通道）
    final result = original.convert(numChannels: 4);

    // 8位白色判断（接近纯白即可，考虑抗锯齿）
    const whiteThreshold = 250; // 8位下的阈值（255是纯白，250接近纯白）

    int transparentCount = 0;
    int totalPixels = result.width * result.height;

    // 遍历每个像素，如果遮罩像素是白色，则将原始图像素设置为透明
    for (var y = 0; y < result.height; y++) {
      for (var x = 0; x < result.width; x++) {
        final maskPixel = resizedMask.getPixel(x, y);

        // 获取RGB值（8位范围：0-255）
        final r = maskPixel.r;
        final g = maskPixel.g;
        final b = maskPixel.b;

        if (r >= whiteThreshold &&
            g >= whiteThreshold &&
            b >= whiteThreshold) {
          // 设置为完全透明（RGBA: 0, 0, 0, 0）
          result.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0));
          transparentCount++;
        }
      }
    }

    debugPrint('擦除统计: 总像素=$totalPixels, 透明像素=$transparentCount, 比例=${(transparentCount / totalPixels * 100).toStringAsFixed(2)}%');

    return result;
  }

  /// 上传到OSS（确保有alpha通道）
  Future<String?> _uploadToOSS(String imagePath) async {
    try {
      // 读取文件并确保有alpha通道
      final file = File(imagePath);
      final imageBytes = await file.readAsBytes();
      final image = img.decodeImage(imageBytes)!;
      final rgbaImage = image.convert(numChannels: 4);

      // 编码为PNG格式（保留透明通道）
      final pngBytes = img.encodePng(rgbaImage);

      // 直接上传Uint8List数据到OSS，避免压缩处理
      final shadeImageUrl = await _uploadPngBytesToOSS(pngBytes);
      return shadeImageUrl;
    } catch (e) {
      debugPrint('_uploadToOSS 上传出错: $e');
      rethrow;
    }
  }

  /// 直接上传PNG字节数据到OSS（不经过压缩）
  Future<String?> _uploadPngBytesToOSS(Uint8List pngBytes) async {
    try {
      // 创建OSS签名信息
      final signModel = await OssHandle().getSignInfo('png');
      if (signModel == null) {
        debugPrint('获取OSS签名失败');
        return null;
      }

      // 设置Content-Type为PNG
      signModel.contentType = 'image/png';

      // 直接上传到OSS
      final resultUrl = await OssHandle().uploadToOSS(signModel, pngBytes);
      if (resultUrl != null) {
        debugPrint('PNG图片上传成功: $resultUrl');
        return resultUrl;
      }

      debugPrint('PNG图片上传失败');
      return null;
    } catch (e) {
      debugPrint('_uploadPngBytesToOSS 上传出错: $e');
      return null;
    }
  }

  /// 手动修复（本地 inpainting，跳转到 loading 页面处理）
  Future<void> _startManualRepair() async {
    // 获取绘制区域实际显示尺寸
    final renderBox =
        compositeKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      EasyLoading.showError('处理失败');
      isProcessing.value = false;
      return;
    }
    final displaySize = renderBox.size;

    EasyLoading.dismiss();
    isProcessing.value = false;

    // 跳转到 Loading 页面，传递手动模式所需的参数
    Get.toNamed(
      RouteName.eraseLoadingPage,
      arguments: {
        'photo': imageUrl,
        'photoMd5': photoMd5,
        'isManualMode': true, // 标记为手动模式
        'displayWidth': displaySize.width,
        'displayHeight': displaySize.height,
        'applyValue': applyValue,
        'drawPaths': drawPaths
            .map((p) => {
                  'points': p.points.map((pt) => {'dx': pt.dx, 'dy': pt.dy}).toList(),
                  'strokeWidth': p.strokeWidth,
                  'toolType': p.toolType.index,
                })
            .toList(),
        'currentPoints': currentPoints
            .map((pt) => {'dx': pt.dx, 'dy': pt.dy})
            .toList(),
        'currentStrokeWidth': strokeWidth.value,
      },
    );
  }

}

