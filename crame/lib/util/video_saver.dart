import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gallery_saver/gallery_saver.dart';

class VideoSaver {
  static final Dio _dio = Dio();

  /// 下载网络视频并保存到系统相册/媒体库
  static Future<void> saveVideo(String videoUrl) async {
    // 权限
    final canSave = await [
      if (Platform.isAndroid) ...[Permission.storage, Permission.videos],
      if (Platform.isIOS) Permission.photos,
    ].request().then((s) => s.values.every((e) => e.isGranted));
    if (!canSave) return;

    EasyLoading.show(status: '下载中...');

    // 下载
    final dir = await getTemporaryDirectory();
    final ext = videoUrl.split('?').first.split('.').last;
    final tmpPath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _dio.download(videoUrl, tmpPath, deleteOnError: true);

    // 存入相册
    await GallerySaver.saveVideo(tmpPath);

    EasyLoading.dismiss();
    EasyLoading.showSuccess('已保存到相册～');
  }
}
