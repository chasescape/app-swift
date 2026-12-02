import 'dart:math';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import '../constant.dart';
import '../mode.dart';
import '../utils.dart';
import '../class_add_method.template.dart';


/// class 添加随机方法
class ConfuseClassAddMethodGenerator extends Generator {
  @override
  Future<String> generate(LibraryReader library, BuildStep buildStep) async  {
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
    final matchCodeList = <ClassCode>[];
    for(final code in classCodeList) {
      var methodToAddCall = code.methods.firstWhereOrNull((element) =>
          methodsToAddCallCustom.contains(element.name));
      methodToAddCall ??= code.methods.firstWhereOrNull((element) =>
          methodsToAddCallDefault.contains(element.name));
      if(methodToAddCall != null) {
        matchCodeList.add(code);
      }
    }

    // 不存在不处理
    if(matchCodeList.isEmpty) {
      return '';
    }

    // init part
    // 获取生成器的输入文件名
    final inputId = buildStep.inputId;
    final classElement = library.classes.firstOrNull!;
    final originFileContent = classElement.source.contents.data;
    var fileContent = originFileContent;

    for (final classCode in matchCodeList) {
      String oriClassStr = getClassContent(originFileContent, classCode);
      String methodStr = getRandomMethodContent(originFileContent, classCode);
      if (methodStr == '') continue;
      // 获取插入的随机模板
      String template = getClassAddMethodTemplate(classCode.name);
      String newClassStr = oriClassStr.replaceFirst(methodStr, '''
          $methodStr
          $template
        ''');
      fileContent = fileContent.replaceFirst(oriClassStr, newClassStr);
    }

    // 写入文件
    // 覆盖原来文件
    String newFilePath = inputId.path;
    saveFile(newFilePath, dartFormatter.format(fileContent));
    // saveFile(newFilePath, fileContent);
    // log.warning('@@@ fileContent: \n $fileContent');

    return '';
  }
}




