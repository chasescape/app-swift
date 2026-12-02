import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:ttfluttersdk/pages/ai_erase/service/erase_service.dart';
import 'package:ttfluttersdk/route/route_name.dart';

class EraseLoadingController extends GetxController {
  /// 原始图片URL
  late String imagePath;

  /// 图片MD5
  late String photoMd5;

  /// 带擦除标记的图片URL（AI模式）
  late String shadeImageUrl;

  /// 是否为手动模式
  late bool isManualMode;

  var applyValue = '';

  /// 手动模式参数
  double displayWidth = 0;
  double displayHeight = 0;
  List<dynamic> drawPathsData = [];
  List<dynamic> currentPointsData = [];
  double currentStrokeWidth = 30;

  final _service = EraseService();

  var isAllowJumpNextPage = true;

  @override
  void onInit() {
    super.onInit();
    imagePath = Get.arguments?['photo'] ?? '';
    photoMd5 = Get.arguments?['photoMd5'] ?? '';
    shadeImageUrl = Get.arguments?['shadeImageUrl'] ?? '';
    isManualMode = Get.arguments?['isManualMode'] ?? false;
    applyValue = Get.arguments?['applyValue'] ?? '';
    // 手动模式参数
    if (isManualMode) {
      displayWidth = Get.arguments?['displayWidth'] ?? 0;
      displayHeight = Get.arguments?['displayHeight'] ?? 0;
      drawPathsData = Get.arguments?['drawPaths'] ?? [];
      currentPointsData = Get.arguments?['currentPoints'] ?? [];
      currentStrokeWidth = Get.arguments?['currentStrokeWidth'] ?? 30;
    }

    debugPrint(
        'EraseLoadingController: imagePath=$imagePath, isManualMode=$isManualMode');

    // 开始处理
    _startProcessing();
  }

  /// 返回按钮点击
  void onBackTap() {
    isAllowJumpNextPage = false;
    Get.back();
  }

  /// 开始处理
  Future<void> _startProcessing() async {
    if (isManualMode) {
      await _startManualProcessing();
    } else {
      await _startAiProcessing();
    }
  }

  /// AI 模式处理（调用接口）
  Future<void> _startAiProcessing() async {
    final startTime = DateTime.now();

    try {
      // 调用擦除接口
      final result = await _service.eraseImage(
        imgUrl: imagePath,
        imgWithShadeImage: shadeImageUrl,
        userImgMd5: photoMd5,
      );

      // 确保至少等待3秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 3000) {
        await Future.delayed(Duration(milliseconds: 3000 - elapsed));
      }

      // 检查是否需要充值/订阅
      if (result.needSubscribe) {
        EasyLoading.showToast('请充值或订阅会员');
        Get.back();
        return;
      }

      if (!isAllowJumpNextPage) {
        return;
      }
      if (result.success && result.resultUrl.isNotEmpty) {
        if (!isAllowJumpNextPage) {
          return;
        }
        // 处理成功，跳转到结果页
        Get.offNamed(
          RouteName.eraseResultPage,
          arguments: {
            'originalPhoto': imagePath,
            'resultPhoto': result.resultUrl,
            'applyValue': applyValue,
          },
        );
      } else {
        // 处理失败
        debugPrint('擦除失败: ${result.message}');
        EasyLoading.showToast(
            result.message.isNotEmpty ? result.message : '处理失败，请重试');
        Get.back();
      }
    } catch (e) {
      debugPrint('处理异常: $e');

      // 确保至少等待3秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 3000) {
        await Future.delayed(Duration(milliseconds: 3000 - elapsed));
      }

      Get.snackbar('错误', '处理失败，请重试');
      Get.back();
    }
  }

  /// 手动模式处理（本地 inpainting）
  Future<void> _startManualProcessing() async {
    final startTime = DateTime.now();

    try {
      // 加载原图
      final originBytes = await _loadImageBytes(imagePath);

      // 在 isolate 中进行图像处理
      final resultBytes = await compute(_processInpainting, {
        'originBytes': originBytes,
        'displayWidth': displayWidth,
        'displayHeight': displayHeight,
        'drawPaths': drawPathsData,
        'currentPoints': currentPointsData,
        'currentStrokeWidth': currentStrokeWidth,
      });

      // 确保至少等待2秒（本地处理比较快，给用户一个反馈）
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 2000) {
        await Future.delayed(Duration(milliseconds: 2000 - elapsed));
      }

      if (resultBytes == null || resultBytes.isEmpty) {
        EasyLoading.showToast('处理失败，请重试');
        Get.back();
        return;
      }

      // 保存到临时文件
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
          '${tempDir.path}/erase_manual_${DateTime.now().millisecondsSinceEpoch}.png');
      await tempFile.writeAsBytes(resultBytes);

      // 跳转到结果页
      Get.offNamed(
        RouteName.eraseResultPage,
        arguments: {
          'originalPhoto': imagePath,
          'resultPhoto': tempFile.path,
          'applyValue': applyValue,
        },
      );
    } catch (e) {
      debugPrint('手动处理异常: $e');

      // 确保至少等待2秒
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      if (elapsed < 2000) {
        await Future.delayed(Duration(milliseconds: 2000 - elapsed));
      }

      Get.snackbar('错误', '处理失败，请重试');
      Get.back();
    }
  }

  /// 加载图片 bytes（支持网络/本地）
  Future<Uint8List> _loadImageBytes(String path) async {
    if (path.startsWith('http')) {
      final client = HttpClient();
      final uri = Uri.parse(path);
      final request = await client.getUrl(uri);
      final response = await request.close();
      final bytes = await consolidateHttpClientResponseBytes(response);
      return bytes;
    } else {
      return await File(path).readAsBytes();
    }
  }
}

/// 在 isolate 中执行 inpainting 处理
Uint8List? _processInpainting(Map<String, dynamic> params) {
  try {
    final Uint8List originBytes = params['originBytes'];
    final double displayWidth = params['displayWidth'];
    final double displayHeight = params['displayHeight'];
    final List<dynamic> drawPathsData = params['drawPaths'];
    final List<dynamic> currentPointsData = params['currentPoints'];
    final double currentStrokeWidth = params['currentStrokeWidth'];

    // 解码原图
    final image = img.decodeImage(originBytes);
    if (image == null) return null;

    final int width = image.width;
    final int height = image.height;

    // 计算缩放比例
    final double scaleX = width / displayWidth;
    final double scaleY = height / displayHeight;

    // 创建遮罩（mask），true 表示需要擦除的区域
    final mask = List.generate(height, (_) => List.filled(width, false));

    // 在遮罩上绘制路径
    void drawPathOnMask(List<dynamic> points, double strokeWidth) {
      if (points.isEmpty) return;
      final scaledStroke = (strokeWidth * (scaleX + scaleY) / 2).round();
      final radius = scaledStroke ~/ 2;

      for (int i = 0; i < points.length; i++) {
        final pt = points[i];
        final x = (pt['dx'] * scaleX).round();
        final y = (pt['dy'] * scaleY).round();

        // 画圆形笔触
        for (int dy = -radius; dy <= radius; dy++) {
          for (int dx = -radius; dx <= radius; dx++) {
            if (dx * dx + dy * dy <= radius * radius) {
              final px = x + dx;
              final py = y + dy;
              if (px >= 0 && px < width && py >= 0 && py < height) {
                mask[py][px] = true;
              }
            }
          }
        }

        // 画线段连接相邻点
        if (i > 0) {
          final prevPt = points[i - 1];
          final x0 = (prevPt['dx'] * scaleX).round();
          final y0 = (prevPt['dy'] * scaleY).round();
          _drawLineOnMask(mask, x0, y0, x, y, radius, width, height);
        }
      }
    }

    // 处理已保存的路径
    for (final pathData in drawPathsData) {
      final points = pathData['points'] as List<dynamic>;
      final strokeW = pathData['strokeWidth'] as double;
      drawPathOnMask(points, strokeW);
    }

    // 处理当前正在绘制的路径
    if (currentPointsData.isNotEmpty) {
      drawPathOnMask(currentPointsData, currentStrokeWidth);
    }

    // 执行 inpainting（扩散填充算法）
    _inpaintImage(image, mask, width, height);

    // 编码为 PNG
    return Uint8List.fromList(img.encodePng(image));
  } catch (e) {
    return null;
  }
}

/// 在遮罩上画线段
void _drawLineOnMask(
    List<List<bool>> mask, int x0, int y0, int x1, int y1, int radius, int width, int height) {
  final dx = (x1 - x0).abs();
  final dy = (y1 - y0).abs();
  final sx = x0 < x1 ? 1 : -1;
  final sy = y0 < y1 ? 1 : -1;
  var err = dx - dy;

  while (true) {
    // 画圆形笔触
    for (int ddy = -radius; ddy <= radius; ddy++) {
      for (int ddx = -radius; ddx <= radius; ddx++) {
        if (ddx * ddx + ddy * ddy <= radius * radius) {
          final px = x0 + ddx;
          final py = y0 + ddy;
          if (px >= 0 && px < width && py >= 0 && py < height) {
            mask[py][px] = true;
          }
        }
      }
    }

    if (x0 == x1 && y0 == y1) break;
    final e2 = 2 * err;
    if (e2 > -dy) {
      err -= dy;
      x0 += sx;
    }
    if (e2 < dx) {
      err += dx;
      y0 += sy;
    }
  }
}

/// 执行 inpainting 填充算法（从边缘向内扩散填充）
void _inpaintImage(img.Image image, List<List<bool>> mask, int width, int height) {
  // 找到所有需要填充的像素
  final toFill = <_Point>[];
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      if (mask[y][x]) {
        toFill.add(_Point(x, y));
      }
    }
  }

  if (toFill.isEmpty) return;

  // 多轮扩散填充，从边缘向内
  final filled = List.generate(height, (_) => List.filled(width, false));
  final maxIterations = 100; // 最大迭代次数防止死循环
  
  for (int iter = 0; iter < maxIterations; iter++) {
    final borderPixels = <_Point>[];
    
    // 找到当前边缘像素（遮罩内但与非遮罩区域相邻）
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        if (mask[y][x] && !filled[y][x]) {
          // 检查是否与非遮罩区域或已填充区域相邻
          bool isBorder = false;
          for (final d in [[-1, 0], [1, 0], [0, -1], [0, 1]]) {
            final nx = x + d[0];
            final ny = y + d[1];
            if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
              if (!mask[ny][nx] || filled[ny][nx]) {
                isBorder = true;
                break;
              }
            }
          }
          if (isBorder) {
            borderPixels.add(_Point(x, y));
          }
        }
      }
    }

    if (borderPixels.isEmpty) break;

    // 对边缘像素进行填充
    for (final p in borderPixels) {
      final color = _sampleSurroundingColor(image, mask, filled, p.x, p.y, width, height);
      image.setPixel(p.x, p.y, color);
      filled[p.y][p.x] = true;
    }
  }
}

/// 采样周围像素颜色
img.Color _sampleSurroundingColor(
    img.Image image, List<List<bool>> mask, List<List<bool>> filled, 
    int x, int y, int width, int height) {
  int totalR = 0, totalG = 0, totalB = 0, totalA = 0;
  int count = 0;
  
  // 采样周围的有效像素（非遮罩或已填充）
  final sampleRadius = 3;
  for (int dy = -sampleRadius; dy <= sampleRadius; dy++) {
    for (int dx = -sampleRadius; dx <= sampleRadius; dx++) {
      if (dx == 0 && dy == 0) continue;
      final nx = x + dx;
      final ny = y + dy;
      if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
        if (!mask[ny][nx] || filled[ny][nx]) {
          final pixel = image.getPixel(nx, ny);
          // 距离加权
          final dist = math.sqrt(dx * dx + dy * dy);
          final weight = (1.0 / dist).round().clamp(1, 10);
          totalR += pixel.r.toInt() * weight;
          totalG += pixel.g.toInt() * weight;
          totalB += pixel.b.toInt() * weight;
          totalA += pixel.a.toInt() * weight;
          count += weight;
        }
      }
    }
  }

  if (count > 0) {
    return img.ColorRgba8(
      (totalR / count).round().clamp(0, 255),
      (totalG / count).round().clamp(0, 255),
      (totalB / count).round().clamp(0, 255),
      (totalA / count).round().clamp(0, 255),
    );
  }

  // 如果周围没有有效像素，返回原像素
  return image.getPixel(x, y);
}

/// 点坐标
class _Point {
  final int x;
  final int y;
  _Point(this.x, this.y);
}

