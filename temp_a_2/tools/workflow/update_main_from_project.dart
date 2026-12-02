import 'dart:io';
import 'dart:convert';

/// 从 project.json 读取配置并更新 main_dev.dart 和 main_prod.dart
/// 用法: dart tools/workflow/update_main_from_project.dart

void main() async {
  final currentDir = Directory.current.path;
  final projectFile = File('$currentDir/project.json');

  // 检查 project.json 是否存在
  if (!await projectFile.exists()) {
    print('错误: project.json 文件不存在');
    exit(1);
  }

  // 读取并解析 project.json
  final projectContent = await projectFile.readAsString();
  final projectData = jsonDecode(projectContent) as Map<String, dynamic>;

  print('读取 project.json 配置...');
  print('  App: ${projectData['App']}');
  print('  Apple ID: ${projectData['appleId']}');

  // 更新两个文件
  var success = true;
  success &= await updateMainFile('main_dev.dart', projectData, 'test', currentDir);
  success &= await updateMainFile('main_prod.dart', projectData, 'prod', currentDir);

  print('');
  if (success) {
    print('✅ 更新完成！');
    print('已更新文件：');
    print('  - lib/main_dev.dart');
    print('  - lib/main_prod.dart');
  } else {
    print('❌ 更新过程中出现错误，请检查上述警告信息');
    exit(1);
  }
}

/// 更新单个 main 文件
Future<bool> updateMainFile(
  String filename,
  Map<String, dynamic> projectData,
  String env,
  String currentDir,
) async {
  final mainFile = File('$currentDir/lib/$filename');

  print('');
  print('处理 $filename ...');

  // 检查文件是否存在
  if (!await mainFile.exists()) {
    print('  警告: 文件不存在: ${mainFile.path}');
    return false;
  }

  // 读取文件内容
  var content = await mainFile.readAsString();

  // 获取环境配置
  final envConfig = projectData[env] as Map<String, dynamic>;
  final adjustConfig = projectData['Adjust'] as Map<String, dynamic>;

  // 更新 runEnv
  content = updateRunEnv(content, env);
  print('  ✓ 更新 runEnv: $env');

  // 更新 API URLs
  content = updateUrl(content, 'apiUrl', envConfig['apiUrl']);
  print('  ✓ 更新 apiUrl: ${envConfig['apiUrl']}');

  content = updateUrl(content, 'h5Url', envConfig['h5Url']);
  print('  ✓ 更新 h5Url: ${envConfig['h5Url']}');

  content = updateUrl(content, 'imUrl', envConfig['imUrl']);
  print('  ✓ 更新 imUrl: ${envConfig['imUrl']}');

  content = updateUrl(content, 'logUrl', envConfig['logUrl']);
  print('  ✓ 更新 logUrl: ${envConfig['logUrl']}');

  // 更新 h5User 和 h5Privacy (只更新文件名部分)
  final h5UserFile = (envConfig['h5User'] as String).split('/').last;
  final h5PrivacyFile = (envConfig['h5Privacy'] as String).split('/').last;
  
  content = updateH5File(content, 'h5User', h5UserFile);
  print('  ✓ 更新 h5User: $h5UserFile');

  content = updateH5File(content, 'h5Privacy', h5PrivacyFile);
  print('  ✓ 更新 h5Privacy: $h5PrivacyFile');

  // 更新 appStoreAppId
  content = updateAppStoreId(content, projectData['appleId']);
  print('  ✓ 更新 appStoreAppId: ${projectData['appleId']}');

  // 更新 Adjust tokens (两个环境都使用相同的配置)
  content = updateAdjustToken(content, 'ajAppToken', adjustConfig['appToken']);
  print('  ✓ 更新 ajAppToken: ${adjustConfig['appToken']}');
  
  content = updateAdjustToken(content, 'ajPurchaseToken', adjustConfig['payToken']);
  print('  ✓ 更新 ajPurchaseToken: ${adjustConfig['payToken']}');

  // 写入更新后的内容
  await mainFile.writeAsString(content);

  print('  ✅ 已完成更新');
  return true;
}

/// 更新 runEnv 参数
String updateRunEnv(String content, String env) {
  return content.replaceAll(
    RegExp(r"runEnv:\s*'[^']*'"),
    "runEnv: '$env'",
  );
}

/// 更新 URL 参数
String updateUrl(String content, String key, String url) {
  return content.replaceAll(
    RegExp("$key:\\s*'[^']*'"),
    "$key: '$url'",
  );
}

/// 更新 h5 文件名参数
String updateH5File(String content, String key, String filename) {
  return content.replaceAll(
    RegExp("$key:\\s*'[^']*'"),
    "$key: '$filename'",
  );
}

/// 更新 appStoreAppId
String updateAppStoreId(String content, String appId) {
  return content.replaceAll(
    RegExp(r"\.appStoreAppId\s*=\s*'[^']*'"),
    ".appStoreAppId = '$appId'",
  );
}

/// 更新 Adjust token
String updateAdjustToken(String content, String key, String token) {
  return content.replaceAll(
    RegExp("\\.$key\\s*=\\s*'[^']*'"),
    ".$key = '$token'",
  );
}
