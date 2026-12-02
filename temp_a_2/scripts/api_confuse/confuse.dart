import 'dart:io';

import 'api_map.dart';

// *******  需要修改的内容 start *********
const targetFileList = [
  // B面
  // './lib/net_api/api_name.dart',
];
// *******  需要修改的内容 end *********

void main(List<String> args) async {
  final cmd = args[0];
  switch (cmd) {
    // 混淆多语言
    case 'encode':
      await doEncodeApi();
      break;
    case 'decode':
      await doDecodeApi();
      break;
  }
}

// 混淆api字段
Future<void> doEncodeApi() async {
  for (final targetFile in targetFileList) {
    File file = File(targetFile);
    String content = await file.readAsString();

    for (final api in apiMap.keys) {
      final encodeApi = apiMap[api];
      content = content.replaceAll(RegExp("'$api'"), '\'$encodeApi\'');
      content = content.replaceAll(RegExp('"$api"'), '\'$encodeApi\'');

    }
    // print('\n $content');
    await file.writeAsString(content);
  }
}

// 还原混淆api字段
Future<void> doDecodeApi() async {
  for (final targetFile in targetFileList) {
    File file = File(targetFile);
    String content = await file.readAsString();

    for (final api in apiMap.keys) {
      final encodeApi = apiMap[api];
      content = content.replaceAll(RegExp("'$encodeApi';"), '\'$api\';');
    }
    print('\n $content');
    await file.writeAsString(content);
  }
}
