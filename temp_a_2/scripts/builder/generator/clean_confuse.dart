import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import '../utils.dart';

/// 清除文件的混淆内容
class ConfuseCleanGenerator extends Generator {
  @override
  Future<String> generate(LibraryReader library, BuildStep buildStep) async {
    // 获取生成器的输入文件名
    final inputId = buildStep.inputId;
    // final filename = inputId.pathSegments.last;
    // log.warning('@@@ filename: $filename');

    tryToDeleteConfuseFile(inputId);


    String fileContent = library.element.source.contents.data;

    // 这条删除标记的正则表达式是试出来
    final confuseFlagRegex = RegExp(
        r'// \*\*\* auto gen by confuse, start.*?auto gen by confuse, end.*?$',
        multiLine: true,
        dotAll: true);
    Iterable<Match> matches = confuseFlagRegex.allMatches(fileContent);
    if (matches.isEmpty) return '';
    for (Match match in matches) {
      // 使用 group(1) 获取匹配到的内容
      String content = match.group(0)!;
      // log.warning('$content');
      fileContent = fileContent.replaceFirst(content, '');
    }
    saveFile(inputId.path, dartFormatter.format(fileContent));
    return '';
  }
}




