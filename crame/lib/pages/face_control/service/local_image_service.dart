import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// 调节类型枚举
enum AdjustType {
  brightness, // 亮度
  contrast,   // 对比度
  saturation, // 饱和度
}

/// 本地图片处理服务
class LocalImageService {
  // 缓存原始图片数据
  Uint8List? _originalImageBytes;
  String? _cachedUrl;

  /// 调节图片参数
  /// [url] 图片URL
  /// [type] 调节类型
  /// [value] 调节值 (0-100)，50为原始值
  Future<String> adjustImage({
    required String url,
    required AdjustType type,
    required int value,
  }) async {
    try {
      // 获取原始图片数据
      Uint8List imageBytes;
      if (_cachedUrl == url && _originalImageBytes != null) {
        imageBytes = _originalImageBytes!;
      } else {
        imageBytes = await _downloadImage(url);
        _originalImageBytes = imageBytes;
        _cachedUrl = url;
      }

      // 在 isolate 中处理图片
      final result = await compute(_processImage, {
        'bytes': imageBytes,
        'type': type.index,
        'value': value,
      });

      // 保存处理后的图片
      final tempDir = await getTemporaryDirectory();
      final fileName = '${type.name}_${value}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(result);

      return file.path;
    } catch (e) {
      debugPrint('LocalImageService adjustImage error: $e');
      return '';
    }
  }

  /// 下载图片
  Future<Uint8List> _downloadImage(String url) async {
    final dio = Dio();
    final response = await dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    if (response.statusCode == 200 && response.data != null) {
      return Uint8List.fromList(response.data!);
    }
    throw Exception('Failed to download image: ${response.statusCode}');
  }

  /// 清除缓存
  void clearCache() {
    _originalImageBytes = null;
    _cachedUrl = null;
  }
}

/// 在 isolate 中处理图片
Uint8List _processImage(Map<String, dynamic> params) {
  final Uint8List bytes = params['bytes'];
  final int typeIndex = params['type'];
  final int value = params['value'];
  final type = AdjustType.values[typeIndex];

  // 解码图片
  final image = img.decodeImage(bytes);
  if (image == null) {
    return bytes;
  }

  img.Image result;

  switch (type) {
    case AdjustType.brightness:
      // 亮度调节：value 0-100
      // 使用像素级别调整，0 → -80, 50 → 0 (原始), 100 → +80
      final brightnessOffset = ((value - 50) * 1.6).toInt(); // -80 到 +80
      result = _adjustBrightness(image, brightnessOffset);
      break;

    case AdjustType.contrast:
      // 对比度调节：value 0-100
      // 0 → 0.5 (低对比度), 50 → 1.0 (原始), 100 → 1.5 (高对比度)
      double contrast;
      if (value <= 50) {
        contrast = 0.5 + (value / 50) * 0.5;
      } else {
        contrast = 1.0 + ((value - 50) / 50) * 0.5;
      }
      result = img.adjustColor(image, contrast: contrast);
      break;

    case AdjustType.saturation:
      // 饱和度调节：value 0-100
      // 0 → 0.2 (接近灰度), 50 → 1.0 (原始), 100 → 1.8 (高饱和)
      double saturation;
      if (value <= 50) {
        saturation = 0.2 + (value / 50) * 0.8;
      } else {
        saturation = 1.0 + ((value - 50) / 50) * 0.8;
      }
      result = img.adjustColor(image, saturation: saturation);
      break;
  }

  // 编码为 JPEG
  return Uint8List.fromList(img.encodeJpg(result, quality: 90));
}

/// 自定义亮度调节函数
img.Image _adjustBrightness(img.Image image, int offset) {
  final result = img.Image.from(image);
  
  for (int y = 0; y < result.height; y++) {
    for (int x = 0; x < result.width; x++) {
      final pixel = result.getPixel(x, y);
      
      // 获取RGB值并调整
      int r = (pixel.r.toInt() + offset).clamp(0, 255);
      int g = (pixel.g.toInt() + offset).clamp(0, 255);
      int b = (pixel.b.toInt() + offset).clamp(0, 255);
      
      // 设置新像素值
      result.setPixelRgba(x, y, r, g, b, pixel.a.toInt());
    }
  }
  
  return result;
}

