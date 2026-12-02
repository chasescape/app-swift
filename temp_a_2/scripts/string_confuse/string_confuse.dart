import 'dart:io';
import 'dart:math';

import 'caesar_cipher.dart';
import '../config.dart';

const toHandleDirectory = [
  './lib',
];
// const 文件筛选
const enumFileFilter = ['_enum.dart', '_e.dart'];
// 文件筛选
const filenameFilter = [];
// 需要混淆的文件列表，精准匹配，防止上面目录过滤掉
const includeFileList = [];
const excludePathFilter = [
  '.g.dart',
  '.gr.dart',
  '.confuse.dart',
  'exclude_string.dart',
  'string_confuse_util.dart',
  'aliyun_oss_request.dart',
  'lib/l10n',
  'lib/main',
  'lib/app.dart',
  'table.dart',
  'string_extension.dart',
  'req_util.dart',
  'svga_widget.dart',
  'net_api/api_name.dart',
];
const excludeStringList = ['dart.vm.product'];
const debug = false;
// *******  需要修改的内容 end *********

// 固定后不再修改 一般正式包名
String password = stringConfusePassword;

const String redColor = '\x1B[31m';
const String greenColor = '\x1B[32m';
const String yellowColor = '\x1B[33m';
const String blueColor = '\x1B[34m';
const String whiteColor = '\x1B[0m';

List<String> allFilePathList = [];

void main(List<String> args) async {
  init();
  final cmd = args[0];
  switch (cmd) {
    // 混淆多语言
    case 'encode':
      await doEncode();
      break;
    case 'decode':
      await doDecode();
      break;
  }
}

// 混淆api字段
Future<void> doEncode() async {
  // 遍历文件
  for (final item in allFilePathList) {
    try {
      // print('file: $item');
      await doEncodeFile(item);
    } catch (e) {
      print('catch $item $e');
    }
  }
}

Future<void> doDecode() async {
  // 遍历文件
  for (final item in allFilePathList) {
    try {
      // print('file: $item');
      await doDecodeFile(item);
    } catch (e) {
      print('catch $item $e');
    }
  }
}

String fileContent = '';
Future<void> doEncodeFile(String targetFile) async {
  final file = File(targetFile);
  fileContent = await file.readAsString();

  // 寻找内容开始
  int startPos = findStartFlag();
  if (startPos == -1) {
    excludeFileLog(file.path);
    startPos = 0;
  }

  // 判断文件是否enum文件 是进行处理
  final result = enumFileFilter.where((filter) => file.path.endsWith(filter));
  if (result.isNotEmpty) {
    print('$targetFile startPos=$startPos enum');
    // 是enum file
    await doEncodeEnumFile(file, startPos);
    return;
  } else {
    print('$targetFile startPos=$startPos');
  }

  // return;
  Set<String> hasReplaceStringSet = {};
  // 匹配字符串
  void matchStringToEncode(String matchStr) {
    final confuseFlagRegex = RegExp(matchStr, multiLine: false, dotAll: true);
    final matches = confuseFlagRegex.allMatches(fileContent, startPos);
    if (matches.isEmpty) return;

    for (Match match in matches) {
      // 使用 group(1) 获取匹配到的内容
      final str = match.group(0)!;
      final strContent = match.group(1)!;
      // 空字符过滤
      if (strContent.trim().isEmpty) continue;
      // 有$符号的过滤
      if (strContent.contains('\$')) continue;
      // 是否存在过滤 不处理的字符串
      final result = excludeStringList.where((item) => str.contains(item));
      if (result.isNotEmpty) continue;

      // 该字符串已经处理过 是否已经替换过
      if (hasReplaceStringSet.contains(strContent)) continue;

      final encodeStr = encrypt(strContent, password);
      // print('$str, $encodeStr');
      fileContent = fileContent.replaceAll(str, "'$encodeStr'.e");
      hasReplaceStringSet.add(str);
    }
  }

  matchStringToEncode("'(.*?)'");
  matchStringToEncode('"(.*?)"');

  bool hasReplace = hasReplaceStringSet.isNotEmpty;

  // 删除原来引入
  bool hasDelete = deleteImport();
  if (!hasReplace && !hasDelete) return;

  // 增加新引用
  if (!isPartOfFile()) {
    fileContent = getImportCode() + fileContent;
  }

  await file.writeAsString(fileContent);
}

// 处理枚举类型文件
Future<void> doEncodeEnumFile(File file, int startPos) async {
  // 寻找枚举型字符变量标记
  const enumStringValue = '// enum_string_value=(.*?)\n';
  final valueReg = RegExp(enumStringValue, multiLine: false, dotAll: true);
  var matches = valueReg.allMatches(fileContent, startPos);
  // 该枚举型文件 没有设置变量注释 不进行处理
  if (matches.isEmpty) return;
  String valueVariable = '';
  // 字符串变量定义的起始位置
  int valueVariableDefinePos = startPos;
  for (final match in matches) {
    valueVariable = match.group(1)!;
    valueVariableDefinePos = match.end;
  }

  // 替换处理
  // 1 将  this.xxx  替换成  this._xxxx   _xxxx
  // 2 将 字符串变量声明的行 xxxx 变成 _xxxx
  // 3 增加 String get xxxx  => _xxxx.e;
  fileContent =
      fileContent.replaceAll('this.$valueVariable', 'this._$valueVariable');
  fileContent = fileContent.replaceFirst(
      valueVariable, '_$valueVariable', valueVariableDefinePos);
  fileContent = fileContent.replaceFirst(
      '\n',
      '\n\tString get $valueVariable => _$valueVariable.e;\n',
      valueVariableDefinePos + valueVariable.length + 1);

  // 字符串匹配加密
  // final enumReg = RegExp(
  //     'enum .*?;',
  //     multiLine: false,
  //     dotAll: true
  // );
  // matches = enumReg.allMatches(fileContent, startPos);
  // if (matches.isEmpty) return;
  // final enumItemListEnd = matches.first.end;

  // 匹配字符串
  bool hasReplace = false;
  void matchStringToEncode(String matchStr) {
    final confuseFlagRegex = RegExp(matchStr, multiLine: false, dotAll: true);
    final matches = confuseFlagRegex.allMatches(fileContent, startPos);
    if (matches.isEmpty) return;

    for (Match match in matches) {
      // 使用 group(1) 获取匹配到的内容
      final str = match.group(0)!;
      final strContent = match.group(1)!;
      final encodeStr = encrypt(strContent, password);
      // print('$str, $encodeStr');
      fileContent = fileContent.replaceFirst(str, "'$encodeStr'", match.start);
      hasReplace = true;
    }
  }

  matchStringToEncode("'(.*?)'");
  matchStringToEncode('"(.*?)"');

  // 删除原来引入
  bool hasDelete = deleteImport();
  if (!hasReplace && !hasDelete) return;

  // 增加新引用
  if (!isPartOfFile()) {
    fileContent = getImportCode() + fileContent;
  }

  await file.writeAsString(fileContent);
}

bool deleteImport() {
  final importRegex = RegExp(
      r'// \*\*\* string-confuse-start.*?string-confuse-end.*?$',
      multiLine: true,
      dotAll: true);
  Iterable<Match> importMatches = importRegex.allMatches(fileContent);
  if (importMatches.isEmpty) return false;
  for (Match match in importMatches) {
    // 使用 group(1) 获取匹配到的内容
    String content = match.group(0)!;
    fileContent = fileContent.replaceFirst(content, '');
  }
  return true;
}

String getImportCode() {
  return '''
// *** string-confuse-start ***
import '$stringConfuseUtilPath';
// *** string-confuse-end ***
''';
}

// 还原混淆api字段
Future<void> doDecodeFile(String targetFile) async {
  File file = File(targetFile);
  fileContent = await file.readAsString();

  // 删除原来引入
  deleteImport();

  // 匹配字符串
  void matchStringToEncode(String matchStr) {
    final confuseFlagRegex = RegExp(matchStr, multiLine: false, dotAll: true);
    final matches = confuseFlagRegex.allMatches(fileContent);
    if (matches.isEmpty) return;
    for (Match match in matches) {
      // 使用 group(1) 获取匹配到的内容
      final str = match.group(0)!;
      final encodeStr = match.group(1)!;
      final decodeStr = decrypt(encodeStr, password);
      // print('$str, $encodeStr');
      fileContent = fileContent.replaceAll(str, "'$decodeStr'");
    }
  }

  matchStringToEncode("'(.*?)'.e");

  // print('\n $fileContent');
  await file.writeAsString(fileContent);
}

void init() {
  // 遍历有所目录, 添加文件
  for (final dir in toHandleDirectory) {
    final fileList = Directory(dir)
        .listSync(recursive: true)
        .where((item) {
          // 非dart文件 排除
          if (!item.path.endsWith('.dart')) {
            return false;
          }
          // 在排除配置里的 排除
          for (final e in excludePathFilter) {
            if (item.path.contains(e)) {
              return false;
            }
          }
          return true;
        })
        .map((item) => item.path)
        .toList();

    allFilePathList.addAll(fileList);
  }

  // 添加精准的文件
  for (final filePath in includeFileList) {
    final result = allFilePathList.where((f) => f.contains(filePath));
    if (result.isNotEmpty) {
      // 已经存在
    } else {
      allFilePathList.add(filePath);
    }
  }
}

int findSymbolLastPos(String symbol) {
  final confuseFlagRegex = RegExp(symbol, multiLine: true, dotAll: true);
  final matches = confuseFlagRegex.allMatches(fileContent);
  if (matches.isEmpty) return -1;
  return matches.last.end;
}

int findStartFlag() {
  int pos = findSymbolLastPos('^ ?import .*?;');
  int pos2 = findSymbolLastPos('^ ?part .*?;');
  int maxPos = max(pos, pos2);
  int pos3 = findSymbolLastPos('^ ?export .*?;');
  maxPos = max(maxPos, pos3);
  return maxPos;
}

bool isPartOfFile() {
  int pos = findSymbolLastPos('^ ?part of .*?;');
  return pos != -1;
}

void excludeFileLog(String content) {
  if (debug) {
    print('$yellowColor $content');
  }
}
