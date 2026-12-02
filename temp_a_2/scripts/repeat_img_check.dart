import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dart_style/dart_style.dart';

// 遍历assets目录，获取内容的hash
final dartFormatter = DartFormatter(fixes: [StyleFix.singleCascadeStatements]);

Future<Map<String, String>> calcAssetsFileHash(String assetsDirPath) async {
  Map<String, String> fileHashMap = {};
  Directory(assetsDirPath)
      .listSync(recursive: true)
      .forEach((FileSystemEntity entity)  {
    if (entity is File && !entity.path.contains('DS_Store')) {
      fileHashMap[entity.path] = '';
    }
  });

  for(final key in fileHashMap.keys) {
    final hash = await getFileHash(key);
    fileHashMap[key] = hash;
  }
  // print('fileHashMap ${fileHashMap.length} = $fileHashMap');
  return fileHashMap;
}

Future<void> writeHashRecordFile(Map<String, String> fileHashMap) async  {
  String fileContent = 'const Map<String, String> assetsFileHashMap = { ';
  // String mapItemContent = '';
  for(final key in fileHashMap.keys) {
    fileContent += '\n \'$key\': \'${fileHashMap[key]}\',';
  }
  fileContent += '\n};';
  final formatFileContent = dartFormatter.format(fileContent);
  await File('assetHash.dart').writeAsString(formatFileContent);
}

Future<String> getFileHash(String filePath) async {
  final file = File(filePath);
  final fileBytes = file.readAsBytesSync().buffer.asUint8List();
  final hash = md5.convert(fileBytes.buffer.asUint8List()).toString();
  return hash;
}

void compareHash(Map<String, String> thisProject, Map<String, String> otherProject) {
  // 1 检查当前项目 是否存在项目文件
  Map<String, List<String>> sameHashFileMap = {};
  Map<String, String> thisProjectHashPathMap = {};
  for(final item in thisProject.entries) {
    final hash = item.value;
    if (thisProjectHashPathMap[hash] != null) {
      // 已经存在项目的hash
      if (sameHashFileMap[hash] == null) {
        // 第一次 暂时存在2个
        sameHashFileMap[hash] = [thisProjectHashPathMap[hash]!, item.key];
      } else {
        sameHashFileMap[hash]?.add(item.key);
      }
    } else {
      thisProjectHashPathMap[hash] = item.key;
    }
  }
  if (sameHashFileMap.isNotEmpty) {
    print('该项目的assets目录 存在相同的文件:');
    for(final item in sameHashFileMap.entries) {
      print('hash=${item.key}, files=${item.value.join(', ')}');
    }
    print('\n \n \n');
  }
  sameHashFileMap.clear();

  for(final other in otherProject.entries) {
    final otherHash = other.value;
    final otherPath = other.key;
    // print('$otherPath $otherHash');
    if (thisProjectHashPathMap[otherHash] != null) {
      // 存在相同的文件
      // 已经存在项目的hash
      if (sameHashFileMap[otherHash] == null) {
        // 第一次 暂时存在2个
        sameHashFileMap[otherHash] = [thisProjectHashPathMap[otherHash]!, otherPath];
      } else {
        sameHashFileMap[otherHash]?.add(otherPath);
      }
    }
  }

  if (sameHashFileMap.isNotEmpty) {
    print('跟别的项目比较，存在相同文件：');
    for(final item in sameHashFileMap.entries) {
      print('hash=${item.key}, files=${item.value.join(', ')}');
    }
  }

  print('检查结束');
}




void main(List<String> args) async {
  // final resMap = await calcAssetsFileHash();
  // await writeHashRecordFile(resMap);
  final otherProjectPath = args[0];
  // 比较两个项目hash文件
  // 获取当前目录的hashMap
  final resMap = await calcAssetsFileHash('assets');
  // 引入别的项目assetHash.dart 内容
  final otherResMap = await calcAssetsFileHash(otherProjectPath);
  compareHash(resMap, otherResMap);
}