import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';
import '../mode.dart';
import '../utils.dart';

// xxx view.dart initState didUpdateWidget build
// xxxlogic.dart onInit onClose
// xxxservice.dart init
final gSpecialFileMethod = {
  "logic": ['onInit', 'onClose'],
  "controller": ['onInit', 'onClose'],
  "view": ['initState', 'didUpdateWidget', 'dispose', 'buildTopBar', 'build'],
  "page": ['initState', 'didUpdateWidget', 'dispose', 'buildTopBar', 'build'],
  "service": ['init', 'onInit'],
  "manager": ['init', 'onInit'],
  "provider": ['initData', 'close', 'dispose'],
};

// class 打乱方法顺序
class ConfuseClassShuffleMethodGenerator extends Generator {
  @override
  Future<String> generate(LibraryReader library, BuildStep buildStep) async {
    final inputId = buildStep.inputId;
    final filename = inputId.pathSegments.last;
    // log.warning('@@@ filename1=$filename ');
    // log.warning('@@@ library.classes.isEmpty=${library.classes.isEmpty}');
    // log.warning('@@@ library.element.parts.isNotEmpty=${library.element.parts.isNotEmpty}');

    // 不存在class
    if (library.classes.isEmpty) return '';
    // 不处理带part的 多个文件不好处理
    if (library.element.parts.isNotEmpty) {
      return '';
    }

    final fileCode = await buildFileCodeInfo(library, buildStep);
    final classElement = library.classes.firstOrNull!;
    final originFileContent = classElement.source.contents.data;

    String fileFeature = '';
    List<String> fileFeatureMethods = [];
    if (filename.contains(RegExp(r'provider.dart$'))) {
      fileFeature = 'provider';
    } else if (filename.contains(RegExp(r'logic.dart$'))) {
      fileFeature = 'logic';
    } else if (filename.contains(RegExp(r'view.dart$'))) {
      fileFeature = 'view';
    } else if (filename.contains(RegExp(r'service.dart$'))) {
      fileFeature = 'service';
    } else if (filename.contains(RegExp(r'controller.dart$'))) {
      fileFeature = 'logic';
    }
    if (fileFeature.isNotEmpty) {
      fileFeatureMethods = gSpecialFileMethod[fileFeature]!;
    }
    // log.warning('@@@ fileFeature=$fileFeature ');

    // 用于替换处理
    String fileContent = originFileContent;
    bool fileHasChange = false;
    int lastMethodEnd = 0;
    for (final classCode in fileCode) {
      List<CodeFragment> methods = [];
      bool isFeature = fileFeatureMethods.isNotEmpty;
      // service 文件名特征不太明显  监测init函数
      if (!isFeature && findMethodsByName(classCode.methods, 'init') != null) {
        // 存在init 函数 走service处理
        fileFeatureMethods = gSpecialFileMethod['service']!;
      }
      if (fileFeatureMethods.isNotEmpty) {
        List<CodeFragment> orderMethods = [];
        for (int i = 0; i < fileFeatureMethods.length; i++) {
          final methodName = fileFeatureMethods[i];
          final result = findMethodsByName(classCode.methods, methodName);
          if (result != null) {
            orderMethods.add(result);
            // if (filename.contains(RegExp(r'service.dart$'))) {
            //   log.warning('@@@ orderMethods result=${result.name}');
            // }
          }
        }

        // 剩余
        List<CodeFragment> otherMethods = classCode.methods.where((item) {
          final result = findMethodsByName(orderMethods, item.name);
          return result == null;
        }).toList();

        // 打乱非指定顺序的
        otherMethods.shuffle();
        // 指定顺序，打乱顺序
        methods = [...orderMethods, ...otherMethods];
      } else {
        methods = [...classCode.methods];
        // 打乱后的顺序
        methods.shuffle();
      }

      for (int i = 0; i < classCode.methods.length; i++) {
        final methodCode = classCode.methods[i];
        final newMethodCode = methods[i];
        // log.warning('@@@ fileContent: ${classCode.name} ${methodCode.name} ${newMethodCode.name}');
        final originSource =
            originFileContent.substring(methodCode.start, methodCode.end);
        final newSource =
            originFileContent.substring(newMethodCode.start, newMethodCode.end);
        fileContent = fileContent.replaceFirstMapped(originSource, (match) {
          lastMethodEnd = match.start + newSource.length;
          // log.warning('@@@ lastMethodEnd: ${methodCode.name} start=${match.start},end=${match.end} lastMethodEnd=$lastMethodEnd');
          return newSource;
        }, lastMethodEnd);

        fileHasChange = true;
      }
    }

    if (fileHasChange) {
      // 写入文件
      // String newFilePath = inputId.path.replaceAll('.dart', '.confuse.dart');
      // 覆盖原来文件
      String newFilePath = inputId.path;
      saveFile(newFilePath, dartFormatter.format(fileContent));
    }
    return '';
  }
}
