import 'dart:io';

/// 合并 main_dev.dart 和 main_prod.dart
/// 使用继承项目的文件内容，但保留当前项目的 setRunEnv 配置
/// 用法: dart tools/merge_main.dart <继承项目路径>

void main(List<String> args) async {
  if (args.isEmpty) {
    print('用法： dart tools/merge_main.dart 继承项目路径');
    print('例如');
    print('  dart tools/merge_main.dart /Users/zja/workplace/flutter/Anna');
    exit(1);
  }

  final sourceProject = args[0];
  final currentDir = Directory.current.path;

  // 检查源项目是否存在
  if (!await Directory(sourceProject).exists()) {
    print('错误: 源项目目录不存在: $sourceProject');
    exit(1);
  }

  // 处理两个文件
  var success = true;
  success &= await mergeMainFile('main_dev.dart', sourceProject, currentDir);
  success &= await mergeMainFile('main_prod.dart', sourceProject, currentDir);

  print('');
  if (success) {
    print('合并完成！');
    print('请检查以下文件：');
    print('  - lib/main_dev.dart');
    print('  - lib/main_prod.dart');
  } else {
    print('合并过程中出现错误，请检查上述警告信息');
    exit(1);
  }
}

/// 提取 setRunEnv 配置的完整内容（从 runEnv: 到 h5Privacy: .*, 结束）
String? extractInitConfig(String content) {
  final pattern = RegExp(r'runEnv:.*?h5Privacy:.*?,', dotAll: true);
  final match = pattern.firstMatch(content);
  return match?.group(0);
}

/// 替换源内容中的 setRunEnv 配置
String replaceInitConfig(String sourceContent, String newInitConfig) {
  final pattern = RegExp(r'runEnv:.*?h5Privacy:.*?,', dotAll: true);
  return sourceContent.replaceFirst(pattern, newInitConfig);
}

/// 合并单个 main 文件
Future<bool> mergeMainFile(
  String filename,
  String sourceProject,
  String currentDir,
) async {
  final sourceFile = File('$sourceProject/lib/$filename');
  final currentFile = File('$currentDir/lib/$filename');

  print('处理 $filename ...');

  // 检查文件是否存在
  if (!await sourceFile.exists()) {
    print('  警告: 源文件不存在: ${sourceFile.path}');
    return false;
  }

  if (!await currentFile.exists()) {
    print('  警告: 当前文件不存在: ${currentFile.path}');
    return false;
  }

  // 读取文件内容
  final currentContent = await currentFile.readAsString();
  final sourceContent = await sourceFile.readAsString();

  // 提取当前项目的 setRunEnv 配置
  final currentInitConfig = extractInitConfig(currentContent);
  if (currentInitConfig == null) {
    print('  警告: 无法提取当前项目的 setRunEnv 配置');
    return false;
  }

  // 替换源项目内容中的 initConfig
  var mergedContent = replaceInitConfig(sourceContent, currentInitConfig);

  // 查找当前项目的 base64 文件
  final base64Info = await findBase64File(currentDir);
  if (base64Info != null) {
    print('  修复 base64 引用: ${base64Info['filename']} -> ${base64Info['varName']}');
    
    // 替换 import 语句
    final importPattern = RegExp(r"import '.*?base64\.dart';");
    mergedContent = mergedContent.replaceAll(
      importPattern,
      "import '${base64Info['filename']}';",
    );
    
    // 替换变量赋值
    final varPattern = RegExp(r'final _logoBase64 = g\w+Base64;');
    mergedContent = mergedContent.replaceAll(
      varPattern,
      "final _logoBase64 = ${base64Info['varName']};",
    );
  }

  // 如果是 main_prod.dart，将 ajAppToken 和 ajPurchaseToken 置为空
  if (filename == 'main_prod.dart') {
    print('  清空 ajAppToken 和 ajPurchaseToken ...');
    mergedContent = mergedContent.replaceAll(
      RegExp(r"\.ajAppToken\s*=\s*'.*?';"),
      ".ajAppToken = '';",
    );
    mergedContent = mergedContent.replaceAll(
      RegExp(r"\.ajPurchaseToken\s*=\s*'.*?';"),
      ".ajPurchaseToken = '';",
    );
  }

  // 查找当前项目的 A.dart 文件中的背景图片
  final bgImageVar = await findBgImageVar(currentDir);
  if (bgImageVar != null) {
    print('  修复 loginBgImage: -> A.$bgImageVar');
    mergedContent = mergedContent.replaceAll(
      RegExp(r'\.loginBgImage\s*=\s*.*?;'),
      '.loginBgImage = A.$bgImageVar;',
    );
  }

  // 写入合并后的内容
  await currentFile.writeAsString(mergedContent);

  print('  ✅ 已完成合并');
  return true;
}

/// 查找当前项目的 base64 文件和变量名
Future<Map<String, String>?> findBase64File(String currentDir) async {
  final libDir = Directory('$currentDir/lib');
  
  if (!await libDir.exists()) {
    return null;
  }

  // 查找以 base64.dart 结尾的文件
  await for (final entity in libDir.list()) {
    if (entity is File && entity.path.endsWith('base64.dart')) {
      final filename = entity.path.split('/').last;
      
      // 读取文件内容查找变量名
      final content = await entity.readAsString();
      final varMatch = RegExp(r'final (g\w+Base64) =').firstMatch(content);
      
      if (varMatch != null) {
        return {
          'filename': filename,
          'varName': varMatch.group(1)!,
        };
      }
    }
  }
  
  return null;
}

/// 查找 A.dart 中的背景图片变量名
Future<String?> findBgImageVar(String currentDir) async {
  final aFile = File('$currentDir/lib/gen_a/A.dart');
  
  if (!await aFile.exists()) {
    return null;
  }

  final content = await aFile.readAsString();
  
  // 查找包含 boot, splash, login, launch 的变量名
  // 优先顺序: boot > splash > login > launch
  final keywords = ['boot', 'splash', 'login', 'launch'];
  
  for (final keyword in keywords) {
    // 使用贪婪匹配以支持 _bg 等后缀
    final pattern = RegExp(r'static final String (assets_\w*' + keyword + r'\w*)\s*=');
    final match = pattern.firstMatch(content);
    if (match != null) {
      return match.group(1);
    }
  }
  
  return null;
}
