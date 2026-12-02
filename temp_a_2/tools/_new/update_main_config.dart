import 'dart:io';
import 'dart:convert';

void main() async {
  // 读取 project.json
  final projectFile = File('project.json');
  if (!projectFile.existsSync()) {
    print('错误: project.json 文件不存在');
    exit(1);
  }

  final projectContent = await projectFile.readAsString();
  final projectData = jsonDecode(projectContent) as Map<String, dynamic>;

  // 获取配置信息
  final testConfig = projectData['test'] as Map<String, dynamic>;
  final prodConfig = projectData['prod'] as Map<String, dynamic>;
  final geApiKey = projectData['geApiKey'] as String? ?? '';

  // 更新 main_dev.dart
  await updateMainFile(
    filePath: 'lib/main_dev.dart',
    runEnv: 'test',
    apiUrl: testConfig['apiUrl'] as String,
    h5Url: testConfig['h5Url'] as String,
    imUrl: testConfig['imUrl'] as String,
    logUrl: testConfig['logUrl'] as String,
    h5User: testConfig['h5User'] as String,
    h5Privacy: testConfig['h5Privacy'] as String,
    geApiKey: geApiKey,
  );

  // 更新 main_prod.dart
  await updateMainFile(
    filePath: 'lib/main_prod.dart',
    runEnv: 'prod',
    apiUrl: prodConfig['apiUrl'] as String,
    h5Url: prodConfig['h5Url'] as String,
    imUrl: prodConfig['imUrl'] as String,
    logUrl: prodConfig['logUrl'] as String,
    h5User: prodConfig['h5User'] as String,
    h5Privacy: prodConfig['h5Privacy'] as String,
    geApiKey: geApiKey,
  );

  print('✅ 配置更新完成！');
}

Future<void> updateMainFile({
  required String filePath,
  required String runEnv,
  required String apiUrl,
  required String h5Url,
  required String imUrl,
  required String logUrl,
  required String h5User,
  required String h5Privacy,
  required String geApiKey,
}) async {
  final mainFile = File(filePath);
  if (!mainFile.existsSync()) {
    print('错误: $filePath 文件不存在');
    return;
  }

  // 提取相对路径（去掉 h5Url 前缀和前导斜杠）
  String getRelativePath(String fullUrl, String baseUrl) {
    if (fullUrl.startsWith(baseUrl)) {
      var path = fullUrl.substring(baseUrl.length);
      // 去掉前导斜杠
      if (path.startsWith('/')) {
        path = path.substring(1);
      }
      return path;
    }
    return fullUrl;
  }

  final relativeH5User = getRelativePath(h5User, h5Url);
  final relativeH5Privacy = getRelativePath(h5Privacy, h5Url);

  // 读取现有文件内容
  var content = await mainFile.readAsString();

  // 使用正则表达式匹配并替换各个配置项
  content = content.replaceAll(
    RegExp(r"runEnv:\s*'[^']*'"),
    "runEnv: '$runEnv'",
  );
  content = content.replaceAll(
    RegExp(r"apiUrl:\s*'[^']*'"),
    "apiUrl: '$apiUrl'",
  );
  content = content.replaceAll(
    RegExp(r"h5Url:\s*'[^']*'"),
    "h5Url: '$h5Url'",
  );
  content = content.replaceAll(
    RegExp(r"imUrl:\s*'[^']*'"),
    "imUrl: '$imUrl'",
  );
  content = content.replaceAll(
    RegExp(r"logUrl:\s*'[^']*'"),
    "logUrl: '$logUrl'",
  );
  content = content.replaceAll(
    RegExp(r"h5User:\s*'[^']*'"),
    "h5User: '$relativeH5User'",
  );
  content = content.replaceAll(
    RegExp(r"h5Privacy:\s*'[^']*'"),
    "h5Privacy: '$relativeH5Privacy'",
  );
  content = content.replaceAll(
    RegExp(r"geApiKey:\s*'[^']*'"),
    "geApiKey: '$geApiKey'",
  );

  await mainFile.writeAsString(content);
  print('✅ 已更新: $filePath');
}
