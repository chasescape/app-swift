import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'dart:io';

import 'package:video_player/video_player.dart';

class VideoWatermark {
  static final Dio _dio = Dio();

  static Future<Size> getVideoResolution(String videoPath) async {
    final controller = VideoPlayerController.file(File(videoPath));
    await controller.initialize();
    final resolution = controller.value.size;
    controller.dispose();
    return resolution;
  }

  /// 支持网络链接或本地文件绝对路径
  static Future<String> addWatermark({
    required String videoPath, // 网络链接或本地绝对路径
    required String watermarkUrl, // 网络水印（PNG）
    double watermarkWidthPercentage = 0.1,
    double marginLeftPercentage = 0.05, // 水印距离左边的百分比
    double marginBottomPercentage = 0.05, // 水印距离底部的百分比
  }) async {
    EasyLoading.showInfo(
      '保存中，请耐心等待～',
      duration: Duration(seconds: 20),
      dismissOnTap: false,
    );
    final tempDir = await getTemporaryDirectory();

    /* 1. 主视频：网络就下载，本地直接用 */
    String inputVideo;
    final isNetworkVideo =
        videoPath.startsWith('http://') || videoPath.startsWith('https://');
    if (isNetworkVideo) {
      final resp = await _dio.get<List<int>>(
        videoPath,
        options: Options(responseType: ResponseType.bytes),
      );
      inputVideo = '${tempDir.path}/input_video.mp4';
      await File(inputVideo).writeAsBytes(resp.data!);
    } else {
      inputVideo = videoPath;
    }

    /* 2. 获取视频分辨率 */
    final videoResolution = await getVideoResolution(inputVideo);
    final videoWidth = videoResolution.width;
    final videoHeight = videoResolution.height;

    /* 3. 计算水印宽度和位置 */
    final watermarkWidth = (videoWidth * watermarkWidthPercentage).round();
    final marginLeft = (videoWidth * marginLeftPercentage).round();
    final marginBottom = (videoHeight * marginBottomPercentage).round();

    /* 4. 水印：只能网络，下载 */
    final waterResp = await _dio.get<List<int>>(
      watermarkUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    final waterPath = '${tempDir.path}/watermark.png';
    await File(waterPath).writeAsBytes(waterResp.data!);

    /* 5. 等比缩放水印 */
    final scaledWaterPath = '${tempDir.path}/scaled_watermark.png';
    await FFmpegKit.execute(
      '-i $waterPath -vf scale=$watermarkWidth:-1:flags=bicubic -frames:v 1 -y $scaledWaterPath',
    );

    /* 6. 输出路径 */
    final now = DateTime.now().millisecondsSinceEpoch;
    final outPath = '${tempDir.path}/marked_video_$now.mp4';

    /* 7. 合成命令 */
    final cmd =
        '-i $inputVideo -i $scaledWaterPath '
        '-filter_complex "[1:v]scale=$watermarkWidth:-1[wm];[0:v][wm]overlay=$marginLeft:H-h-$marginBottom" '
        '-c:v h264_videotoolbox -b:v 4M -preset fast -c:a copy -y $outPath';

    /* 5. 执行并判断成败 */
    final session = await FFmpegKit.execute(cmd);
    final returnCode = await session.getReturnCode();
    if (!ReturnCode.isSuccess(returnCode)) {
      final fail = await session.getFailStackTrace();
      throw () {
        EasyLoading.dismiss();
        Exception('FFmpeg 失败: $fail');
      };
    }

    /* 6. 存入相册 */
    final success = await GallerySaver.saveVideo(outPath);
    if (success != true) {
      throw () {
        EasyLoading.dismiss();
        Exception('存入相册失败');
      };
    } else {
      EasyLoading.dismiss();
      EasyLoading.showSuccess('已保存到相册～');
    }

    return outPath;
  }
}
