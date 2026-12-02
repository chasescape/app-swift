import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

import 'image_core.dart';
Directory directory = Directory('./scripts/image_confuse/images'); // 替换为你的图片文件夹路径

void main(List<String> args) async {
  // 获取目录中所有文件
  List<File> files = directory.listSync(recursive: true).whereType<File>().toList();

  for (File file in files) {
    if (!file.path.endsWith('.png')) {
      continue;
    }

    // 读取图片文件
    img.Image image = img.decodeImage(file.readAsBytesSync())!;
    doImageDrawPixel(image);
    List<int> bytes = img.encodePng(image);

    // 保存新的图片
    // file.writeAsBytesSync(bytes);
    final newFilePath = file.path.replaceAll('.png', '_new.png');
    final newFile = File(newFilePath);
    newFile.writeAsBytesSync(bytes);
  }

  listFileHash();
}

void listFileHash() async {
  // 获取目录中所有文件
  List<File> files = directory.listSync(recursive: true).whereType<File>().toList();
  for (File file in files) {
    if (!file.path.endsWith('.png')) {
      continue;
    }

    final fileBytes = file.readAsBytesSync().buffer.asUint8List();
    final hash = md5.convert(fileBytes.buffer.asUint8List()).toString();
    print('${file.path} $hash');
  }
}