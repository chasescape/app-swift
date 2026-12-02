import 'dart:io';
import 'package:yaml_edit/yaml_edit.dart';

void main(List<String> args) async {
  await mapAssetsFolder('');
}

/// 根据assets/目录  生成pubspec.yaml  flutter/assets 内容
Future<void> mapAssetsFolder(String target) async {
  final pFile = File('${target}pubspec.yaml');
  final content = pFile.readAsStringSync();

  final yaml = YamlEditor(content);
  final assetsDir = [
    'assets/',
  ];
  // 读取assets/ 一级目录
  Directory('${target}assets').listSync(recursive: false).forEach((FileSystemEntity entity) {
    final subDirName = entity.path.split('/').last;
    if (subDirName.contains('.DS_Store') ||
        subDirName.contains('2.0x') ||
        subDirName.contains('3.0x') ||
        entity is File) {
      return;
    }

    assetsDir.add('assets/$subDirName/');

    // print('xxxxxx assets/$subDirName');
  });

  yaml.update(['flutter', 'assets'], assetsDir);

  // 最后保存
  pFile.writeAsStringSync(yaml.toString());
}