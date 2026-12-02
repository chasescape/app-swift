// 多语言处理脚本
import 'dart:io';
import '../config.dart';
import 'caesar_cipher.dart';

// *******  需要修改的内容 start *********
const l10nFilePath = './lib/l10n/intl_keys.dart';
// 一般使用英文的
const keysPath = './lib/l10n/string_res_en.dart';
const allFileList = [
  './lib/l10n/string_res_en.dart',
];
// *******  需要修改的内容 end *********
const debug = true;
// 固定后不再修改 一般正式包名
String password = stringConfusePassword;

const String redColor = '\x1B[31m';
const String greenColor = '\x1B[32m';
const String yellowColor = '\x1B[33m';
const String blueColor = '\x1B[34m';
const String whiteColor = '\x1B[0m';

Map<String, String> encodeKeyMapKey = {};
Map<String, String> keyMapEncodeKey = {};

void main(List<String> args) async {
  final cmd = args[0];
  switch (cmd) {
    // 混淆多语言
    case 'encode':
      await getIntlKeys();
      await encodeAllFile();
      await wrapL10n();
      break;
    case 'decode':
      await decodeAllFile();
      break;
  }
}

// 获取多语言的key
Future<void> getIntlKeys() async {
  final file = File(keysPath);
  final fileContent = await file.readAsString();

  void matchKeyToEncode(String matchStr) {
    final keyReg = RegExp(matchStr, multiLine: true, dotAll: true);
    final matches = keyReg.allMatches(fileContent);
    if (matches.isEmpty) return;
    for (Match match in matches) {
      // final str = match.group(0)!;
      final key = match.group(1)!;
      // final start = match.start;
      final keyEncodeStr = encrypt(key, password);
      keyMapEncodeKey[key] = keyEncodeStr;
      encodeKeyMapKey[keyEncodeStr] = key;
    }
  }

  // 双引号的
  matchKeyToEncode('"([^"]+)":');
  // 单引号的
  matchKeyToEncode("'([^']+)':");
}

Future<void> encodeAllFile() async {
  // 遍历文件
  for (final item in allFileList) {
    // print('$whiteColor file: $item');
    await encodeFile(item);
  }
}

Future<void> encodeFile(String filePath) async {
  final file = File(filePath);
  var fileContent = await file.readAsString();

  // 处理key部分
  void keyToEncode(String matchStr) {
    final keyReg = RegExp(matchStr, multiLine: false, dotAll: true);
    var matches = keyReg.allMatches(fileContent);
    if (matches.isEmpty) return;
    for (Match match in matches) {
      final str = match.group(0)!;
      final key = match.group(1)!;
      // final start = match.start;
      final keyEncodeStr = keyMapEncodeKey[key];
      if (keyEncodeStr != null) {
        // 加密 变为单引号
        fileContent = fileContent.replaceAll(str, "'$keyEncodeStr':");
      } else {
        excludeFileLog('key=$key str=$str');
      }
    }
  }

  // 单引号
  keyToEncode("'([^']+)':");
  // 双引号
  keyToEncode('"([^"]+)":');

  // 处理value部分
  void valueToEncode(String matchStr) {
    final valueReg = RegExp(matchStr, multiLine: false, dotAll: true);
    var matches = valueReg.allMatches(fileContent);
    if (matches.isEmpty) return;
    for (final match in matches) {
      final str = match.group(0)!;
      final value = match.group(1)!;
      // final start = match.start;
      var valueEncode = encrypt2(value, password);
      fileContent = fileContent.replaceAll(str, "'$valueEncode',");
    }
  }

  valueToEncode("'([^']+)' ?,");
  valueToEncode('"([^"]+)" ?,');

  await file.writeAsString(fileContent);
}

Future<void> decodeAllFile() async {
  // 遍历文件
  for (final item in allFileList) {
    // print('$whiteColor file: $item');
    await decodeFile(item);
  }
}

Future<void> decodeFile(String filePath) async {
  final file = File(filePath);
  var fileContent = await file.readAsString();

  // 处理key部分
  void keyToEncode(String matchStr) {
    final keyReg = RegExp(matchStr, multiLine: false, dotAll: true);
    var matches = keyReg.allMatches(fileContent);
    if (matches.isEmpty) return;
    for (Match match in matches) {
      final str = match.group(0)!;
      final encodeKey = match.group(1)!;
      // final start = match.start;
      final key = decrypt2(encodeKey, password);
      fileContent = fileContent.replaceAll(str, "'$key':");
    }
  }

  // 单引号
  keyToEncode("'([^']+)':");

  // 处理value部分
  void valueToEncode(String matchStr) {
    final valueReg = RegExp(matchStr, multiLine: false, dotAll: true);
    var matches = valueReg.allMatches(fileContent);
    if (matches.isEmpty) return;
    for (final match in matches) {
      final str = match.group(0)!;
      final valueEncode = match.group(1)!;
      // final start = match.start;
      final value = decrypt2(valueEncode, password);
      fileContent = fileContent.replaceAll(str, "'$value',");
    }
  }

  valueToEncode("'([^']+)' ?,");

  await file.writeAsString(fileContent);
}

void excludeFileLog(String content) {
  if (debug) {
    print('$yellowColor $content');
  }
}

// 接口文件调用处理
Future<void> wrapL10n() async {
  final file = File(l10nFilePath);
  var fileContent = await file.readAsString();

  void changeKey(String matchStr, String encodeKey) {
    final getKeyReg = RegExp(matchStr);
    // 使用 replaceAllMapped 来进行替换
    fileContent = fileContent.replaceAllMapped(getKeyReg, (match) {
      // match.group(1) 是前面的捕获组，match.group(0) 是整个匹配
      final matchStr = match.group(0)!;
      String key = match.group(1)!;
      return matchStr.replaceAll(key, encodeKey).replaceAll('.tr', '.tr.e2');
    });
  }

  // 替换key处理
  for (final key in keyMapEncodeKey.keys) {
    final encodeKey = keyMapEncodeKey[key];
    changeKey('"($key)".tr ?;', encodeKey!);
    changeKey("'($key)'.tr ?;", encodeKey);
  }

  // 插入引入
  fileContent = getImportCode() + fileContent;

  // print(fileContent);
  await file.writeAsString(fileContent);
}

String getImportCode() {
  return '''
// *** string-confuse-start ***
import '$stringConfuseUtilPath';
// *** string-confuse-end ***
''';
}
