import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import './config.dart';

// 混淆assets资源脚本

// *******  需要修改的内容 start *********
const genARoot = './lib/gen_a';
// *******  需要修改的内容 end *********



// 创建备份目录
const assetsRoot = 'assets';

const resAFileName = 'A.dart';
const resBFileName = 'B.dart';

const resAFilePath = '$genARoot/$resAFileName';
const resBFilePath = '$genARoot/$resBFileName';
const aMapFilePath = '$genARoot/A_map.dart';
const bMapFilePath = '$genARoot/B_map.dart';

// 备份资源目录
Map<String, bool> createdDirMap = {};
List<String> assetsSubDirectory = [];

void main(List<String> args) async {
  final cmd = args[0];
  switch (cmd) {
    case 'init':
      await init();
      break;
    case 'getNoUseImage':
      await getNoUseImage();
      break;

  // 混淆Assets资源
    default:
      await confuseAssets();
  }
}

Future<void> init() async {
  File aMapFile = File(aMapFilePath);
  if (!aMapFile.existsSync()) {
    aMapFile.writeAsStringSync('final Map<String, String> AMap = { };');
  }
  File bMapFile = File(bMapFilePath);
  if (!bMapFile.existsSync()) {
    bMapFile.writeAsStringSync('final Map<String, String> BMap = { };');
  }
}

Future<void> getNoUseImage() async {
  final errorEntity = <String>[];

  Directory(assetsRoot)
      .listSync(recursive: true)
      .forEach((FileSystemEntity entity) {
    if (entity is File && !entity.path.contains('DS_Store')) {
      final fileParts = entity.uri.pathSegments
          .where((element) => element.isNotEmpty)
          .toList();
      if (fileParts.length > 2) {
        if (fileParts[1] == '2.0x' || fileParts[1] == '3.0x') {
          return;
        }
        // 存在3层目录 不完整文件，可能没有引用的
        errorEntity.add(entity.path);
      }
    }
  });

  if (errorEntity.isNotEmpty) {
    print('存在没有引用的资源文件（可能没用），可执行下面语句删除: ');
    print('rm -rf ${errorEntity.join(' ')}');
  }
}

Future<void> confuseAssets() async {
  final startTime = DateTime.timestamp();

  /// 2. 遍历记录assets子目录
  recordAssetsSubdirectory();

  /// 2.2 混淆A.dart资源
  await confuseAFilename();

  /// 2.3 混淆其他资源
  await confuseBFilename();

  /// 2.4 删除空的资源目录
  await delEmptyDir();

  print('beforeBuild 耗时: ${DateTime.timestamp().difference(startTime)}');
}

// 遍历记录assets子目录
List<String> recordAssetsSubdirectory() {
  Directory(assetsRoot)
      .listSync(recursive: false)
      .forEach((FileSystemEntity entity) {
    if (entity is File) {
    } else if (entity is Directory) {
      String dirname =
      entity.uri.pathSegments.lastWhere((element) => element.isNotEmpty);
      // 记录assets目录子目录
      assetsSubDirectory.add(dirname);
    }
  });
  return assetsSubDirectory;
}

// 混淆dart资源常量值
Future<void> confuseAFilename() async {
  // print('start confuseFilename');

  String aContent = '';
  String aMapContent = 'final Map<String, String> AMap = { ';

  File aFile = File(resAFilePath);
  File aMapFile = File(aMapFilePath);
  try {
    aContent = await aFile.readAsString();
    // print(aContent);
  } catch (e) {
    print(e.toString());
  }
  RegExp regex = RegExp(r'String (\w+)\s*=\s*"([^"]+)";', multiLine: true);
  const encoder = Utf8Encoder();

  for (final match in regex.allMatches(aContent)) {
    try{
      String key = match.group(1)!;

      // resource file
      String filePath = match.group(2)!;
      List<String> filePathPartArr = filePath.split('/');

      // 创建备份资源目录
      if (filePathPartArr.length > 1 &&
          !createdDirMap.containsKey(filePathPartArr[1])) {
        // 将assets需要操作的子目录备份
        final secondCategory = filePathPartArr[1];
        createdDirMap[secondCategory] = true;
      }

      // 找出相应的资源 进行改名
      String filename = filePathPartArr[filePathPartArr.length - 1];
      final filenamePartArr = filename.split('.');
      String fileSuffix = filenamePartArr[filenamePartArr.length - 1];

      final content = encoder.convert('$app$filePath');
      final newFilename = '${md5.convert(content)}.$fileSuffix';

      // filePathPartArr[filePathPartArr.length - 1] = newFilename;

      // 改名当前资源文件
      File currentFile = File(filePath);
      // 新路径
      // String newFilePath = filePathPartArr.join('/');
      String newFilePath = '$assetsRoot/$newFilename';
      await currentFile.rename(newFilePath);

      // 2.0x目录修改
      await handleSubDirectory(filePath, newFilename, '2.0x');
      // 3.0x目录修改
      await handleSubDirectory(filePath, newFilename, '3.0x');

      aContent = aContent.replaceFirst(filePath, newFilePath);

      aMapContent += '\n \'$filePath\': \'$newFilePath\',';
    }catch(e) {
      print(e.toString());
    }
  }

  aMapContent += '\n};';
  await aFile.writeAsString(aContent);
  await aMapFile.writeAsString(aMapContent);

  // 清除为空的文件
}

Future<void> confuseBFilename() async {
  String bContent = '';
  String bMapContent = 'final Map<String, String> BMap = { ';

  File bFile = File(resBFilePath);
  File bMapFile = File(bMapFilePath);
  try {
    bContent = await bFile.readAsString();
    // print(aContent);
  } catch (e) {
    print(e.toString());
  }

  final otherDirectory =
  assetsSubDirectory.where((item) => createdDirMap[item] == null).toList();
  const encoder = Utf8Encoder();
  final errorEntity = <String>[];
  for (final dir in otherDirectory) {
    String dirPath = '$assetsRoot/$dir';

    try{    // 遍历目录下文件 例如sourds
      Directory(dirPath)
          .listSync(recursive: false)
          .forEach((FileSystemEntity entity) {
        try{   if (entity is File) {
          String filePath = entity.path;
          String filename = entity.uri.pathSegments.last;
          final filenamePartArr = filename.split('.');
          String fileSuffix = filenamePartArr[filenamePartArr.length - 1];
          final content = encoder.convert('$app$filePath');
          final newFilename = '${md5.convert(content)}.$fileSuffix';
          final newFilePath = '$assetsRoot/$newFilename';
          entity.renameSync(newFilePath);

          bContent = bContent.replaceFirst(filePath, newFilePath);
          bMapContent += '\n \'$filePath\': \'$newFilePath\',';
        } else if (entity is Directory) {
          print('资源目录固定为3级，如 assets/xxx/xxx.jpg');
          print('${entity.path} 该路径应为文件 而不是目录');
          errorEntity.add(entity.path);
        }}catch(e){
          print(e.toString());
        }
      });}catch(e){
      print(e.toString());
    }

    if (errorEntity.isNotEmpty) {
      print('存在错误资源目录，可执行下面语句删除: ');
      print('rm -rf ${errorEntity.join(' ')}');
    }
  }

  bMapContent += '\n};';
  await bFile.writeAsString(bContent);
  await bMapFile.writeAsString(bMapContent);
}

Future<void> handleSubDirectory(
    String filePath, String newFilename, String dir) async {
  List<String> filePathPartArr = filePath.split('/');
  // 找出相应的资源 进行改名
  String filename = filePathPartArr[filePathPartArr.length - 1];
  filePathPartArr[filePathPartArr.length - 1] = dir;
  filePathPartArr.add(filename);
  final currentFile = File(filePathPartArr.join('/'));
  if (currentFile.existsSync()) {
    // 路径目录存在dir子目录的情况  2.0x 3.0x
    final directory = Directory('$assetsRoot/$dir');
    if (!directory.existsSync()) {
      directory.createSync();
    }
    String newFilePath = '$assetsRoot/$dir/$newFilename';
    // filePathPartArr[filePathPartArr.length - 1] = newFilename;
    await currentFile.rename(newFilePath);
  }
}

Future<String> createDirectory(Directory file) async {
  try {
    bool exists = await file.exists();
    if (!exists) {
      await file.create();
    } else {
      print("${file.path} 已存在");
    }
  } catch (e) {
    print(e.toString());
  }
  return file.path.toString();
}

void copyDirectory(Directory source, Directory destination) {
  source.listSync(recursive: false).forEach((FileSystemEntity entity) {
    if (entity is File) {
      File file = File(entity.path);
      String newPath = '${destination.path}/${file.uri.pathSegments.last}';
      file.copySync(newPath);
    } else if (entity is Directory) {
      String dirname =
      entity.uri.pathSegments.lastWhere((element) => element.isNotEmpty);
      Directory subDirectory = Directory('${destination.path}/$dirname');
      subDirectory.createSync();
      copyDirectory(entity, subDirectory);
    }
  });
}


Future<void> delEmptyDir() async {
  List<String> assetsSubDir = [];
  List<String> emptyDir = [];
  Map<String, List<String>> notEmptyDir = {};

  Directory(assetsRoot)
      .listSync(recursive: false)
      .forEach((FileSystemEntity entity) {
    if (entity is File) {
    } else if (entity is Directory) {
      // entity.path;
      String dirname = entity.uri.pathSegments.lastWhere((element) => element.isNotEmpty);
      if (dirname == '2.0x' || dirname == '3.0x') {
        return;
      }
      assetsSubDir.add(entity.path);
    }
  });

  // 子目录是否为空检测
  for(final subDir in assetsSubDir) {
    Directory(subDir)
        .listSync(recursive: false)
        .forEach((FileSystemEntity entity) {
      if (entity is File) {
        if (entity.path.toLowerCase().contains('.ds_store')) {
          // 过滤Ds_store文件
          return;
        }
        if (notEmptyDir[subDir] == null) {
          notEmptyDir[subDir] = [];
        }
        notEmptyDir[subDir]!.add(entity.path);
      } else if (entity is Directory) {
        // entity.path;
        String dirname = entity.uri.pathSegments.lastWhere((element) => element.isNotEmpty);
        if (dirname == '2.0x' || dirname == '3.0x' || dirname.toLowerCase().contains('.ds_store')) {
          return;
        }
        notEmptyDir[subDir]!.add(entity.path);
      }
    });

    if (notEmptyDir[subDir] == null) {
      emptyDir.add(subDir);
    }
  }

  if (notEmptyDir.isNotEmpty) {
    // 存在目录有非扁平化处理的图片或文件
    // 需要提示删除
    print('assets存在未处理文件');
    for(final item in notEmptyDir.entries) {
      print('目录名: ${item.key}  文件: ${item.value}');
    }
    exit(9);
  }

  for(final item in emptyDir) {
    // 删除目录以及里面内容
    Directory directory = Directory(item);
    directory.deleteSync(recursive: true);
  }
}