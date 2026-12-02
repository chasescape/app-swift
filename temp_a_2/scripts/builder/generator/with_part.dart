import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';
import '../utils.dart';
import '../add_part_file.template.dart';
import '../constant.dart';
import '../mode.dart';


/// 文件增加part of 混淆代码
class ConfuseWithPartGenerator extends Generator {
  @override
  Future<String> generate(LibraryReader library, BuildStep buildStep) async {
    // 不存在class
    if (library.classes.isEmpty) return '';
    // 不处理带part的 多个文件不好处理
    if (library.element.parts.isNotEmpty) {
      // log.warning('@@@ library.element.parts: ${library.element.parts.length} ${library.element.parts}');
      return '';
    }

    final concreteClasses = library.classes.where((element) =>
        !isGenericType(element) && !element.isAbstract
    );
    if(concreteClasses.isEmpty) {
      // 只有泛型和抽象类的不处理
      return '';
    }

    /// 寻找init等特殊函数 进行调用
    final classCodeList = await buildClassCodesFromClassElements(concreteClasses, buildStep);
    final methodToCallMap = <String, CodeFragment>{};
    final matchClassList = <ClassCode>[];
    for(final code in classCodeList) {
      var methodToAddCall = code.methods.firstWhereOrNull((element) =>
          methodsToAddCallCustom.contains(element.name));
      methodToAddCall ??= code.methods.firstWhereOrNull((element) =>
          methodsToAddCallDefault.contains(element.name));
      if(methodToAddCall != null) {
        methodToCallMap[code.name] = methodToAddCall;
        matchClassList.add(code);
        print('find method: ${code.name}::${methodToAddCall.name}');
      }
    }

    //不存在需要插入调用入口函数的不处理
    if(matchClassList.isEmpty) {
      return '';
    }

    final inputId = buildStep.inputId;
    final filename = inputId.pathSegments.last;
    final pureFilename = filename.split('.').first;
    Map<String, String> partCallCodeMap = {};
    // final classCode = matchClassList.first;
    // final classElement = concreteClasses.firstWhere((element) => element.displayName == classCode.name);
    // final methodToAddCall = methodToCallMap[classCode.name]!;


    // 处理part逻辑内容
    String partFileContent = getPartOfString(filename);
    for(final code in matchClassList) {
      final classname = code.name;
      final classElement = concreteClasses.firstWhere((element) => element.displayName == classname);
      final classVariables = getClassSimpleTypeVariables(classElement);
      final methodToAddCall = methodToCallMap[classname]!;
      final template = getPartOfTemplate(classname, classVariables, methodToAddCall.name);
      partFileContent += template[0];
      partCallCodeMap[classname] = template[1];
    }

    // 写入part文件
    String partFilePath = inputId.path.replaceAll(filename, '$pureFilename.confuse.dart');
    saveFile(partFilePath, dartFormatter.format(partFileContent));


    final originFileContent = concreteClasses.first.source.contents.data;
    var fileContent = originFileContent;

    for (final classCode in matchClassList) {
      String oriClassStr = getClassContent(originFileContent, classCode);
      // log.warning('@@@ methodCode: ${methodCode.name} ${methodCode.start} ${methodCode.end} ${fileContent.substring(methodCode.start, methodCode.end)}');
      // 查看是否有存在插入类的混淆函数
      String addClassCallCode = '';
      RegExp addClassMethodReg = RegExp('_cPrefix_.*_cSuffix');

      RegExp releaseFalseReg = RegExp('_cpRF_.*_csRF');
      String releaseFalseMethod = '';
      for(final methodCode in classCode.methods) {
        if (releaseFalseReg.hasMatch(methodCode.name)) {
          releaseFalseMethod = methodCode.name;
          break;
        }
      }
      for(final methodCode in classCode.methods) {
        if (addClassMethodReg.hasMatch(methodCode.name)) {
          if (releaseFalseMethod.isEmpty) {
            addClassCallCode = '''
            $confuseCodeStartFlag
            ${methodCode.name}();
            $confuseCodeEndFlag
          ''';
          } else  {
            // 存在判断条件
            addClassCallCode = '''
            $confuseCodeStartFlag
            if ($releaseFalseMethod()) {
              ${methodCode.name}();
            }
            $confuseCodeEndFlag
          ''';
          }

          break;
        }
      }

      final classname = classCode.name;
      final methodToAddCall = methodToCallMap[classname]!;
      final oriMethodStr = getMethodContent(originFileContent, methodToAddCall);
      // 在函数开头 插入调用代码
      final newMethodStr = oriMethodStr.replaceFirst(
          '{', '{ ${partCallCodeMap[classname]} \n $addClassCallCode'
      );
      final newClassStr = oriClassStr.replaceFirst(oriMethodStr, newMethodStr);
      fileContent = fileContent.replaceFirst(oriClassStr, newClassStr);
    }

    // import part文件
    final confuseFlagRegex = RegExp(r'^import .*?\n', multiLine: true, dotAll: true);
    Iterable<Match> confuseFlagMatches = confuseFlagRegex.allMatches(fileContent);
    int lastImportEnd = 0;
    for (Match match in confuseFlagMatches) {
      lastImportEnd = match.end;
    }
    String partString = getPartString(pureFilename);
    fileContent = fileContent.replaceRange(lastImportEnd, lastImportEnd, partString);

    try {
      saveFile(inputId.path, dartFormatter.format(fileContent));
    } catch(e) {
      print("Dart formtter error: $e");
      print("\n$fileContent\n");
    }

    return '';
  }
}





