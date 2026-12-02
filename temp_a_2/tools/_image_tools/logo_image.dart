import 'dart:io';

/// 处理xcode项目的logo内容
void main(List<String> args) async {
  await formatXcodeLogo();
}

/// 对xcode项目的logo内容进行格式化
Future<void> formatXcodeLogo() async {
  // 检测 ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json
  // 判断是否新格式，是的话，不用再处理
  final dir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
  final pFile = File('${dir.path}/Contents.json');
  final content = pFile.readAsStringSync();

  // 是否包含iphone 和 ipad 字样,
  // "idiom" : "iphone",
  // "idiom" : "ipad",
  final iphoneStr = '"idiom" : "iphone"';
  final ipadStr = '"idiom" : "ipad"';
  if (!content.contains(iphoneStr) || !content.contains(ipadStr)) {
    // 不包含 推测已经是新格式
    print('xcode logo 已经是新格式，不再处理');
    return;
  }


  // 获取其中的1024x1024文件
  String filename1024 = getOldContent1024Filename(content);
  // 如果png 转jpg
  String newFilename = filename1024;
  if (newFilename.endsWith('.png')) {
    // 转jpg
    await png2Jpg('${dir.path}/$newFilename');
    //
    newFilename = newFilename.replaceFirst('.png', '.jpg');
  }

  // 删除目录下所有文件除了图片
  dir.listSync(recursive: false).forEach((FileSystemEntity entity) {
    final subDirName = entity.path.split('/').last;
    if (subDirName.contains(newFilename)) {
      // 排除新图片文件
    } else {
      // 进行删除
      entity.deleteSync();
    }
  });

  final newContent = getNewContentJson(newFilename);
  File('ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json').writeAsStringSync(newContent);
}

Future<void> png2Jpg(String logoPath) async {
  String newLogoPath = logoPath.replaceFirst('.png', '.jpg');
  String tmp = '$newLogoPath.tmp.jpg';
  try {
    // 执行命令并等待结果
    final result = await Process.run(
      'ffmpeg',
      ['-i', logoPath, '-q:v', '3', tmp],
      workingDirectory: Directory.current.path,
    );


    // 转符合JFIF标准的logo
    await Process.run(
      'sips',
      ['-s', 'format', 'jpeg', tmp, '--out', newLogoPath],
      workingDirectory: Directory.current.path,
    );

    File(logoPath).deleteSync();
    File(tmp).deleteSync();


  } catch (e) {
    print('❌ 执行压缩命令时出错: $e');
  }
}

String getOldContent1024Filename(String content) {
  // 先定位 1024x1024
  // 找到sign的前一行位置
  String flag = '"size" : "1024x1024"';
  int index  = content.indexOf(flag);

  // 在定位 filename
  String flag2 = '"filename" : "';
  index  = content.indexOf(flag2, index);

  final filenameStart = index + flag2.length;
  final filenameEnd = content.indexOf('"', filenameStart);
  return content.substring(filenameStart, filenameEnd);
}


String getNewContentJson(String filename) {
  return
'''
{
  "images" : [
    {
      "filename" : "$filename",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "appearances" : [
        {
          "appearance" : "luminosity",
          "value" : "dark"
        }
      ],
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "appearances" : [
        {
          "appearance" : "luminosity",
          "value" : "tinted"
        }
      ],
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''';
}


