import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

// *******  需要修改的内容 start *********
// 多语言key配置文件路径
const strKeysRootFilePath = './lib/l10n/intl_keys.dart';
// 多语言资源文件路径
const languageFiles = {
  'en': './lib/l10n/string_res_en.dart',
  // 其他语言文件路径
};
// *******  需要修改的内容 end *********

// 备份资源目录
Map<String, bool> createdDirMap = {};
List<String> assetsSubDirectory = [];

void main(List<String> args) async {
  final cmd = args[0];
  switch (cmd) {
    // 混淆多语言
    case 'confuseStringKeys':
      await confuseStringKeys();
      break;
  }
}

// 混淆多语言string keys 字符串
Future<void> confuseStringKeys() async {
  String stringKeysContent = '';
  final stringResContents = <String, String>{};

  File file = File(strKeysRootFilePath);
  stringKeysContent = await file.readAsString();

  for (var lang in languageFiles.keys) {
    File resFile = File(languageFiles[lang]!);
    stringResContents[lang] = await resFile.readAsString();
  }

  const encoder = Utf8Encoder();
  final enStrings = extractStrings(stringResContents['en']!);

  enStrings.forEach((key, value) {
    final content = encoder.convert(key);
    final keyId = md5.convert(content).toString();
    stringKeysContent =
        stringKeysContent.replaceFirst('\'$key\'.atr', '\'$keyId\'.atr');
    stringKeysContent =
        stringKeysContent.replaceFirst('\'$key\'.tr', '\'$keyId\'.tr');

    for (var lang in languageFiles.keys) {
      stringResContents[lang] =
          stringResContents[lang]!.replaceFirst('\'$key\'', '\'$keyId\'');
    }
  });

  await file.writeAsString(stringKeysContent);

  for (var lang in languageFiles.keys) {
    File resFile = File(languageFiles[lang]!);
    await resFile.writeAsString(stringResContents[lang]!);
  }
}

// 提取多语言文件中的键值对
Map<String, String> extractStrings(String content) {
  final regex = RegExp(r"'(.*?)':\s*'(.*?)'", multiLine: true);
  final matches = regex.allMatches(content);
  final result = <String, String>{};

  for (final match in matches) {
    final key = match.group(1)!;
    final value = match.group(2)!;
    result[key] = value;
  }

  return result;
}
