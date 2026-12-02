import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:image/image.dart' as img;

class ImageWatermark {
  static Future<Uint8List> addNetworkWatermark(
    String mainImageUrl,
    String watermarkUrl, {
    double watermarkWidthPercentage = 0.07, // 水印占主图宽度的 10%
    double marginLeftPercentage = 0.05, // 水印距离左边边的百分比
    double marginBottomPercentage = 0.05, // 水印距离底部的百分比
  }) async {
    final dio = Dio();

    // 1. 下载主图
    final mainResp = await dio.get<List<int>>(
      mainImageUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    final img.Image main = img.decodeImage(Uint8List.fromList(mainResp.data!))!;

    // 2. 获取主图分辨率
    final mainWidth = main.width;
    final mainHeight = main.height;

    // 3. 计算水印宽度和高度
    final watermarkWidth = (mainWidth * watermarkWidthPercentage).round();

    // 4. 下载水印（PNG 带透明）
    final waterResp = await dio.get<List<int>>(
      watermarkUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    img.Image water = img.decodeImage(Uint8List.fromList(waterResp.data!))!;

    // 5. 等比缩放水印
    final scale = watermarkWidth / water.width;
    final newWidth = (water.width * scale).round();
    final newHeight = (water.height * scale).round();
    water = img.copyResize(water, width: newWidth, height: newHeight);

    // 6. 定位
    final dstX = (mainWidth * marginLeftPercentage).round();
    final dstY =
        mainHeight - newHeight - (mainHeight * marginBottomPercentage).round();

    // 7. 用 drawImage 保留 alpha 合成
    img.compositeImage(
      main,
      water,
      dstX: dstX,
      dstY: dstY,
      blend: img.BlendMode.alpha,
    );

    // 6. 返回
    return Uint8List.fromList(img.encodePng(main)); // 用 PNG 保留透明
  }
}
