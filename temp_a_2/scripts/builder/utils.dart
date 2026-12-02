import 'dart:io';
import 'dart:math';
import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';
import 'package:dart_style/dart_style.dart';
import 'constant.dart';
import 'mode.dart';

final dartFormatter = DartFormatter(fixes: [StyleFix.singleCascadeStatements]);

extension FirstWhereNullable<T> on List<T> {
  /// The first element satisfying [test], or `null` if there are none.
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

void tryToDeleteConfuseFile(AssetId inputId) {
  String filePath = inputId.path;
  String filename = inputId.pathSegments.last;
  final pureFilename = filename.split('.').first;
  String partFilePath = filePath.replaceAll(filename, '$pureFilename.confuse.dart');
  final file = File(partFilePath);
  if (file.existsSync()) {
    file.deleteSync();
  }
}

void deleteFile(String filePath) {
  File(filePath).deleteSync();
}

void saveFile(String filePath, String content) {
  File file = File(filePath);
  file.writeAsStringSync(content);
}


Future<List<ClassCode>> buildFileCodeInfo(LibraryReader library, BuildStep buildStep) async {
  // final classElement = library.classes.firstOrNull!;
  // final originFileContent = classElement.source.contents.data;

  List<ClassCode> fileCode = [];
  for(final classElement in library.classes) {
    // 分析class
    final classNode = await buildStep.resolver.astNodeFor(classElement);
    final classCode = ClassCode(
        type: CodeType.classType,
        name: classElement.displayName,
        start: classNode!.offset,
        end: classNode!.end);
    fileCode.add(classCode);

    for(final methodElement in classElement.methods) {
      final methodNode = await buildStep.resolver.astNodeFor(methodElement);
      final methodCode = CodeFragment(
          type: CodeType.methodType,
          name: methodElement.displayName,
          start: methodNode!.offset,
          // start: methodNode!.beginToken.end,
          end: methodNode!.end);
      classCode.addMethod(methodCode);
      // log.warning('method: ${originFileContent.substring(methodNode!.beginToken.end, methodCode!.end)}');
    }
  }

  return fileCode;
}

Future<List<ClassCode>> buildClassCodesFromClassElements(Iterable<ClassElement> elements, BuildStep buildStep) async {
  List<ClassCode> fileCode = [];
  for(final classElement in elements) {
    // 分析class
    final classNode = await buildStep.resolver.astNodeFor(classElement);
    final classCode = ClassCode(
        type: CodeType.classType,
        name: classElement.displayName,
        start: classNode!.offset,
        end: classNode!.end);
    fileCode.add(classCode);

    for(final methodElement in classElement.methods) {
      final methodNode = await buildStep.resolver.astNodeFor(methodElement);
      final methodCode = CodeFragment(
          type: CodeType.methodType,
          name: methodElement.displayName,
          start: methodNode!.offset,
          // start: methodNode!.beginToken.end,
          end: methodNode!.end);
      classCode.addMethod(methodCode);
      // log.warning('method: ${originFileContent.substring(methodNode!.beginToken.end, methodCode!.end)}');
    }
  }

  return fileCode;
}


String getClassContent(String fileCotent, ClassCode classCode) {
  return fileCotent.substring(classCode.start, classCode.end);
}

String getMethodContent(String fileContent, CodeFragment methodCode) {
  return fileContent.substring(methodCode.start, methodCode.end);
}

String getRandomMethodContent(String fileContent, ClassCode classCode) {
  if (classCode.methods.isEmpty) return '';
  final methodCode = classCode.methods[Random().nextInt(classCode.methods.length)];
  return getMethodContent(fileContent, methodCode);
}


bool isGenericType(ClassElement classElement) {
  // 检查类是否有类型参数
  final typeParameters = classElement.typeParameters;

  // 如果类型参数不为空，说明这是一个泛型类
  return typeParameters.isNotEmpty;
}


/// 获取文件中定义顶层变量
/// Returns all [TopLevelVariableElement] members in [reader]'s library that
/// have a type of [num].
Iterable<TopLevelVariableElement> topLevelNumVariables(LibraryReader reader) =>
    reader.allElements.whereType<TopLevelVariableElement>().where(
          (element) =>
      element.type.isDartCoreNum ||
          element.type.isDartCoreInt ||
          element.type.isDartCoreDouble,
    );


/// 获取类的简单定义变量
Map<String, List<String>> getClassSimpleTypeVariables(ClassElement classElement) {
  Map<String, List<String>> ret = {};
  for (final field in classElement.fields) {
    List<String>? opList;
    bool isSetter = field.setter?.isSetter ?? false;
    if (isSetter) {
      continue;
    }
    String key = '';
    if (field.type.isDartCoreBool) {
      key = 'bool';
    } else if (field.type.isDartCoreString) {
      key = 'string';
    } else if (field.type.isDartCoreNum || field.type.isDartCoreInt || field.type.isDartCoreDouble) {
      key = 'num';
    }

    if (key.isEmpty) return ret;

    if (field.isStatic) {
      key += 'Static';
    }
    if (field.toString().contains('?')) {
      // 支持空值
      key += 'Null';
    }


    if (ret[key] == null) ret[key] = [];
    opList = ret[key];

    if (opList != null) {
      opList.add(field.name);
    }
  }
  return ret;
}


CodeFragment? findMethodsByName(List<CodeFragment> arr, String methodName) {
  for (final item in arr) {
    if (item.name == methodName) {
      return item;
    }
  }
  return null;
}


/// 构建生产环境 必然运行不到的代码（运行时假）, 但开发环境又能走到
var gReleaseSureFalseCount = 0;
List<String> createReleaseSureFalseCode(String methodName) {
  // 必然为假 -> 大概率为假 （百亿分支之1为真）
  // 时间戳 % oneYearTime == one number

  //  one year  31536000000  11位数 百亿
  const oneYearUnit = 365 * 24 * 3600 * 1000;
  final rand = 10000 + gReleaseSureFalseCount ++;
  String fMethodName = '${methodName}ReleaseSureFalse';
  String template = '''
  // ignore: non_constant_identifier_names
  bool $fMethodName() {
    if (!const bool.fromEnvironment('dart.vm.product')) return true;
    // 1/$oneYearUnit 概率为真  百亿分之一为真
    return (DateTime.now().millisecondsSinceEpoch % $oneYearUnit) == $rand;
  }
''';

  return [
    fMethodName,
    template,
  ];
}