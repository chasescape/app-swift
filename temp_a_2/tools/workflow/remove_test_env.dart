import 'dart:io';

/// 将TestEnv转换为ProductEnv
/// 用于生产环境构建时配置生产环境
void main() {
  print('========================================');
  print('开始将TestEnv转换为ProductEnv...');
  print('========================================\n');

  final projectDir = Directory.current.path;
  int modifiedCount = 0;

  // 1. 将TestEnv配置转换为ProductEnv
  print('步骤 1/3: 转换TestEnv为ProductEnv...');
  final testEnvRunFile = File('$projectDir/.run/TestEnv.run.xml');

  if (testEnvRunFile.existsSync()) {
    // 读取TestEnv配置
    String content = testEnvRunFile.readAsStringSync();

    // 转换为ProductEnv配置
    content = content.replaceAll('name="TestEnv"', 'name="ProductEnv"');
    content = content.replaceAll('value="TestEnv"', 'value="ProductEnv"');
    content = content.replaceAll('lib/main_dev.dart', 'lib/main_prod.dart');

    // 写入ProductEnv配置文件
    final productEnvRunFile = File('$projectDir/.run/ProductEnv.run.xml');
    productEnvRunFile.writeAsStringSync(content);

    // 删除TestEnv配置文件
    testEnvRunFile.deleteSync();

    print('  ✓ 已转换: .run/TestEnv.run.xml → .run/ProductEnv.run.xml');
    print('    - Name: TestEnv → ProductEnv');
    print('    - Entrypoint: main_dev.dart → main_prod.dart');
    print('    - Flavor: TestEnv → ProductEnv');
    modifiedCount++;
  } else {
    print('  - 跳过(TestEnv.run.xml不存在)');
  }

  // 删除其他测试环境文件
  final filesToRemove = [
    'build_ios_test.sh',
    'lib/main_dev.dart',
    'ios/Runner.xcodeproj/xcshareddata/xcschemes/TestEnv.xcscheme',
  ];

  for (final filePath in filesToRemove) {
    final file = File('$projectDir/$filePath');
    if (file.existsSync()) {
      file.deleteSync();
      print('  ✓ 已删除: $filePath');
      modifiedCount++;
    } else {
      print('  - 跳过(不存在): $filePath');
    }
  }

  // 2. 修改Xcode项目配置
  print('\n步骤 2/3: 修改Xcode项目配置...');
  final pbxprojPath = '$projectDir/ios/Runner.xcodeproj/project.pbxproj';
  final pbxprojFile = File(pbxprojPath);

  if (pbxprojFile.existsSync()) {
    String content = pbxprojFile.readAsStringSync();

    // 统计修改前的配置项数量
    final beforeTestEnvCount = 'TestEnv'.allMatches(content).length;

    // 步骤2.1: 删除 TestEnv 相关的 build configuration 完整块
    // 通过查找配置块的开始和结束位置来删除
    List<String> lines = content.split('\n');
    List<int> linesToRemove = [];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      // 查找 TestEnv 配置块的开始
      if (line.contains('/* Debug-TestEnv */') || line.contains('/* Release-TestEnv */')) {
        // 向下查找配置块的结束
        int braceCount = 0;
        int startLine = i;
        bool foundStart = false;

        for (int j = i; j < lines.length; j++) {
          final currentLine = lines[j];

          // 计算大括号数量
          braceCount += currentLine.split('{').length - 1;
          braceCount -= currentLine.split('}').length - 1;

          if (!foundStart && currentLine.contains('{')) {
            foundStart = true;
          }

          if (foundStart && braceCount == 0 && currentLine.contains('};')) {
            // 找到配置块结束
            for (int k = startLine; k <= j; k++) {
              linesToRemove.add(k);
            }
            break;
          }
        }
      }
    }

    // 从后往前删除行，避免索引变化
    if (linesToRemove.isNotEmpty) {
      linesToRemove.sort((a, b) => b.compareTo(a));
      for (int lineIndex in linesToRemove) {
        lines.removeAt(lineIndex);
      }
      content = lines.join('\n');
      print('  ✓ 已删除 Debug-TestEnv 和 Release-TestEnv 配置块 (${linesToRemove.length} 行)');
    }

    // 步骤2.2: 从 XCConfigurationList 中移除 TestEnv 引用
    // 使用更简单可靠的方式：逐行删除包含 TestEnv 的配置行
    List<String> configLines = content.split('\n');
    List<int> configLinesToRemove = [];

    for (int i = 0; i < configLines.length; i++) {
      final line = configLines[i];
      // 查找包含 TestEnv 配置引用的行
      if (line.contains('/* Debug-TestEnv */') || line.contains('/* Release-TestEnv */')) {
        configLinesToRemove.add(i);
      }
    }

    // 从后往前删除行，避免索引变化
    if (configLinesToRemove.isNotEmpty) {
      configLinesToRemove.sort((a, b) => b.compareTo(a));
      for (int lineIndex in configLinesToRemove) {
        configLines.removeAt(lineIndex);
      }
      content = configLines.join('\n');
      print('  ✓ 已从 XCConfigurationList 删除 ${configLinesToRemove.length} 个 TestEnv 配置引用');
    }

    // 步骤2.3: 删除 PBXFileReference 中的 TestEnv 文件引用
    // 删除包含 testenv.xcconfig 的 PBXFileReference 行
    List<String> refLines = content.split('\n');
    List<int> refLinesToRemove = [];

    for (int i = 0; i < refLines.length; i++) {
      final line = refLines[i];
      // 查找包含 testenv.xcconfig 的 PBXFileReference 行
      if (line.contains('testenv.xcconfig') && line.contains('PBXFileReference')) {
        // 删除整行
        refLinesToRemove.add(i);
      }
    }

    if (refLinesToRemove.isNotEmpty) {
      refLinesToRemove.sort((a, b) => b.compareTo(a));
      for (int lineIndex in refLinesToRemove) {
        refLines.removeAt(lineIndex);
      }
      content = refLines.join('\n');
      print('  ✓ 已从 PBXFileReference 删除 ${refLinesToRemove.length} 个 TestEnv 文件引用');
    }

    // 步骤2.4: 删除 PBXGroup Pods 中的 TestEnv 文件引用
    // 查找 Pods 组并删除其中的 TestEnv 文件行
    List<String> groupLines = content.split('\n');
    List<int> groupLinesToRemove = [];
    bool inPodsGroup = false;
    int podsGroupIndent = 0;

    for (int i = 0; i < groupLines.length; i++) {
      final line = groupLines[i];
      // 检测是否进入 Pods 组
      if (line.contains('780AEF6ACCE3A3EB7CD9E3DB') && line.contains('/* Pods */')) {
        inPodsGroup = true;
        // 获取缩进级别
        podsGroupIndent = line.indexOf('isa');
        continue;
      }

      // 检测是否离开 Pods 组
      if (inPodsGroup) {
        final currentIndent = line.isEmpty ? 0 : line.indexOf(RegExp('[^\\s]'));
        if (line.contains('};') && currentIndent <= podsGroupIndent) {
          inPodsGroup = false;
          continue;
        }
      }

      // 在 Pods 组内，删除包含 testenv 的行
      if (inPodsGroup && line.contains('testenv.xcconfig')) {
        groupLinesToRemove.add(i);
      }
    }

    if (groupLinesToRemove.isNotEmpty) {
      groupLinesToRemove.sort((a, b) => b.compareTo(a));
      for (int lineIndex in groupLinesToRemove) {
        groupLines.removeAt(lineIndex);
      }
      content = groupLines.join('\n');
      print('  ✓ 已从 PBXGroup 删除 ${groupLinesToRemove.length} 个 TestEnv 文件引用');
    }

    // 统计修改后的配置项数量
    final afterTestEnvCount = 'TestEnv'.allMatches(content).length;
    final removedConfigs = beforeTestEnvCount - afterTestEnvCount;

    if (removedConfigs > 0 ||
        linesToRemove.isNotEmpty ||
        configLinesToRemove.isNotEmpty ||
        refLinesToRemove.isNotEmpty ||
        groupLinesToRemove.isNotEmpty) {
      pbxprojFile.writeAsStringSync(content);
      print('  ✓ 已从 project.pbxproj 移除所有 TestEnv 相关配置');
      modifiedCount++;
    } else {
      print('  - 未发现 TestEnv 配置，跳过修改');
    }
  } else {
    print('  ✗ 未找到 project.pbxproj 文件');
  }

  // 3. 添加生产环境签名配置（如果尚未配置）
  print('\n步骤 3/3: 检查生产环境签名配置...');
  if (pbxprojFile.existsSync()) {
    String content = pbxprojFile.readAsStringSync();

    // 检查是否已配置生产环境签名
    if (!content.contains('CODE_SIGN_IDENTITY[sdk=iphoneos*]')) {
      print('  - 警告: 未配置生产环境签名，请手动配置以下项:');
      print('    • CODE_SIGN_IDENTITY = "iPhone Distribution"');
      print('    • DEVELOPMENT_TEAM = <你的Team ID>');
      print('    • PROVISIONING_PROFILE_SPECIFIER = <你的配置文件名>');
    } else {
      print('  ✓ 生产环境签名配置已存在');
    }
  }

  print('\n========================================');
  print('完成! 共处理 $modifiedCount 项');
  print('========================================');

  if (modifiedCount == 0) {
    print('\n提示: 项目可能已经是生产环境配置，或已被清理过。');
  } else {
    print('\n建议: 请检查 Xcode 项目配置，确认生产环境签名信息正确。');
    print('建议: 请运行 "cd ios && pod install" 重新生成 CocoaPods 配置。');
    print('\n转换结果:');
    print('  • Android Studio运行配置: TestEnv → ProductEnv');
    print('  • 入口文件: lib/main_dev.dart → lib/main_prod.dart');
    print('  • Flavor: TestEnv → ProductEnv');
    print('  • Xcode project: 已移除所有 TestEnv 配置和文件引用');
  }
}
