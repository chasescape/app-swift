import 'dart:io';
import 'package:image/image.dart' as img;
import 'image_core.dart';

// *******  需要修改的内容 start *********
// 不进行混淆的图片路径，多用于A面图片
// const excludePathList = ['/aimg/'];
const excludePathList = [];
// *******  需要修改的内容 end *********

const imageFileType = ['png',];


void main(List<String> args) async {
  final cmd = args[0];
  switch (cmd) {
    case 'encode':
      await drawAssetImage();
      break;
  }
}

Future<void> drawAssetImage() async {
  print('开始图片混淆');
  final startTime = DateTime.timestamp();
  final assetDir = Directory('./assets');
  // 获取目录中所有文件
  List<File> allImageFileList =
      assetDir.listSync(recursive: true).whereType<File>().where((item) {
    final filePath = item.path;
    final result = imageFileType.firstWhere(
        (fileType) => filePath.endsWith(fileType),
        orElse: () => 'nothing');
    if (result == 'nothing') return false;
    for (final excludeItem in excludePathList) {
      if (filePath.contains(excludeItem)) {
        return false;
      }
    }
    return true;
  }).toList();

  for (File file in allImageFileList) {
    // print('before draw ${file.path}');
    // 读取图片文件
    img.Image image = img.decodeImage(file.readAsBytesSync())!;
    doImageDrawPixel(image);
    List<int> bytes = [];

    if (isJpg(file.path)) {
      bytes = img.encodeJpg(image);
    } else {
      bytes = img.encodePng(image);
    }
    // 保存图片
    file.writeAsBytesSync(bytes);
    // print('after draw ${file.path}');
  }

  print('图片混淆耗时: ${DateTime.timestamp().difference(startTime)}');
}


bool isJpg(String filePath) {
  final f = filePath.toLowerCase();
  return f.endsWith('.jpg') || f.endsWith('.jpeg');
}