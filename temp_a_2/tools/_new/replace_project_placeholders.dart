import 'dart:io';
import 'dart:convert';

// 直接导入 StringReplacer 类以便自定义配置
import '../util/rs.dart' show StringReplacer;

/// 从 project.json 读取配置并替换项目中的占位符
///
/// 使用示例:
/// ```bash
/// dart tools/replace_project_placeholders.dart
/// ```
void main(List<String> args) async {
  print('🚀 开始替换项目占位符...\n');

  // 读取 project.json
  final projectJsonFile = File('project.json');
  if (!await projectJsonFile.exists()) {
    print('❌ 错误: project.json 文件不存在');
    exit(1);
  }

  final jsonContent = await projectJsonFile.readAsString();
  final projectConfig = jsonDecode(jsonContent) as Map<String, dynamic>;

  // 提取配置信息
  final appName = projectConfig['App'] as String?;
  final testConfig = projectConfig['test'] as Map<String, dynamic>?;
  final prodConfig = projectConfig['prod'] as Map<String, dynamic>?;

  if (appName == null || testConfig == null || prodConfig == null) {
    print('❌ 错误: project.json 配置不完整');
    exit(1);
  }

  // 生成替换值
  final testPkg = testConfig['iosPkg'] as String; // 测试环境包名
  final prodPkg = prodConfig['iosPkg'] as String; // 生产环境包名
  final projectNameLower = appName.toLowerCase(); // 项目名（小写）
  final projectNameDisplay = _toDisplayName(appName); // 包显示名称（首字母大写）

  print('📋 配置信息:');
  print('  App: $appName');
  print('  测试环境包名: $testPkg');
  print('  生产环境包名: $prodPkg');
  print('  项目名（小写）: $projectNameLower');
  print('  包显示名称: $projectNameDisplay');
  print('');

  // 定义替换映射
  final replacements = [
    {
      'old': 'net.funny.temp.preview',
      'new': testPkg,
      'desc': '测试环境包名'
    },
    {
      'old': 'net.funny.temp.product',
      'new': prodPkg,
      'desc': '生产环境包名'
    },
    {'old': 'temp_a_2', 'new': projectNameLower, 'desc': '项目名（小写）'},
    {'old': 'TempA2', 'new': projectNameDisplay, 'desc': '包显示名称'},
  ];

  // 执行替换
  for (final replacement in replacements) {
    final oldStr = replacement['old']!;
    final newStr = replacement['new']!;
    final desc = replacement['desc']!;

    print('🔄 替换 $desc: "$oldStr" -> "$newStr"');

    // 使用 StringReplacer 直接配置，支持多种文件类型
    final replacer = StringReplacer(
      oldString: oldStr,
      newString: newStr,
      extensions: [
        'dart',
        'yaml',
        'md',
        'gradle',
        'xml',
        'plist',
        'pbxproj',
        'json',
        'properties',
        'swift',
        'kt',
        'java',
        'sh',
      ],
      searchDirs: [
        'lib',
        'android',
        'ios',
        '.',
      ],
      excludeDirs: [
        '.dart_tool',
        'build',
        '.git',
        '.idea',
        '.gradle',
        'Pods',
        'tools',
      ],
      dryRun: false,
      verbose: false,
    );

    await replacer.execute();
    print('');
  }

  print('✅ 所有占位符替换完成!');
}

/// 将应用名称转换为显示名称（首字母大写）
///
/// 例如: "wiza" -> "Wiza", "myApp" -> "MyApp"
String _toDisplayName(String appName) {
  if (appName.isEmpty) return appName;

  // 如果已经是首字母大写，直接返回
  if (appName[0] == appName[0].toUpperCase()) {
    return appName;
  }

  // 首字母大写
  return appName[0].toUpperCase() + appName.substring(1);
}
