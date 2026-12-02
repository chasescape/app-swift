import 'dart:io';

import '_argo_size/pbx_parser.dart';
import 'util/export_list_template.dart';

/// 命令行工具
/// 带 -p 参数为生产环境，否则测试环境
void main(List<String> arguments) {
  bool isProduction = false;
  if (arguments.isNotEmpty) {
    for (var i = 0; i < arguments.length; i++) {
      if (arguments[i] == "-p") {
        /// 生产环境
        isProduction = true;
        break;
      }
    }
  }

  const xcodeProjPath = 'ios/Runner.xcodeproj/project.pbxproj';

  try {
    print('开始解析 iOS 项目配置...');

    // 使用结构化 PBX 解析器
    final parser = PBXParser.fromFile(xcodeProjPath);
    final project = parser.parse();

    print('✅ PBX 文件解析完成');

    // 生成 export plist
    if (isProduction) {
      generateProductionExportPlist(project);
    } else {
      generateTestExportPlist(project);
    }

  } catch (e, stackTrace) {
    print('❌ 处理失败: $e');
    print('堆栈跟踪: $stackTrace');
    exit(1);
  }
}

/// 生成测试环境 export plist
void generateTestExportPlist(PBXProject project) {
  print('\n📋 生成测试环境导出配置...');

  // 从 PBX 配置中提取值
  final bundleId = PBXParser.getBundleId(project, 'Release', isTest: true);
  final teamId = PBXParser.getDevelopmentTeam(project, 'Release', isTest: true);
  final provisioningProfile = PBXParser.getProvisioningProfile(project, 'Release', isTest: true);

  print('📄 从 PBX 配置中提取的信息:');
  print('   Bundle ID: $bundleId');
  print('   Team ID: $teamId');
  print('   Provisioning Profile: $provisioningProfile');

  if (bundleId == null || teamId == null || provisioningProfile == null) {
    print('❌ 无法从 PBX 配置中提取完整的配置信息');
    exit(1);
  }

  // 生成 export plist 内容
  final plistContent = getTestExportPListTemplate(
    bundleId,
    provisioningProfile,
    teamId,
  );

  // 保存到文件
  final outputFile = File('ExportDevelopment.plist');
  outputFile.writeAsStringSync(plistContent);

  print('✅ 测试环境导出配置已生成: ${outputFile.path}');
}

/// 生成生产环境 export plist
void generateProductionExportPlist(PBXProject project) {
  print('\n📋 生成生产环境导出配置...');

  // 从 PBX 配置中提取值
  final bundleId = PBXParser.getBundleId(project, 'Release', isTest: false);
  final teamId = PBXParser.getDevelopmentTeam(project, 'Release', isTest: false);
  final provisioningProfile = PBXParser.getProvisioningProfile(project, 'Release', isTest: false);

  print('📄 从 PBX 配置中提取的信息:');
  print('   Bundle ID: $bundleId');
  print('   Team ID: $teamId');
  print('   Provisioning Profile: $provisioningProfile');

  if (bundleId == null) {
    print('❌ 无法从 PBX 配置中提取 Bundle ID');
    exit(1);
  }

  // 对于生产环境，如果某些值为空，使用已知的工作默认值
  final finalBundleId = bundleId;
  final finalTeamId = teamId ?? ''; // 默认团队 ID
  final finalProvisioningProfile = provisioningProfile ?? ''; // 默认 provisioning profile

  if (teamId == null || provisioningProfile == null) {
    print('⚠️  生产环境某些配置为空，使用默认值:');
    if (teamId == null) print('   Team ID: $finalTeamId (默认值)');
    if (provisioningProfile == null) print('   Provisioning Profile: $finalProvisioningProfile (默认值)');
  }

  // 生成 export plist 内容
  final plistContent = getProductionExportPListTemplate(
    finalBundleId,
    finalProvisioningProfile,
    finalTeamId,
  );

  // 保存到文件
  final outputFile = File('ExportDistribution.plist');
  outputFile.writeAsStringSync(plistContent);

  print('✅ 生产环境导出配置已生成: ${outputFile.path}');
}