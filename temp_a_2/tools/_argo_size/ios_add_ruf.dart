import 'dart:io';
import 'ios_util.dart';

/// 命令行工具
void main(List<String> arguments) {
  print('声网大小优化配置：');
  RufManager.addRufToBuildPhase();
  RufManager.podFileSetting();
}

/// 自动Xcode添加的"Removing Unnecessary Frameworks"构建步骤
class RufManager {
  static const String scriptName = 'Removing Unnecessary Frameworks';
  static const String rufComment = '/* $scriptName */';

  static const String podFileStartFlag = '# ************** 声网包体积处理 start ******************';

  /// 默认需要移除的Agora框架
  static const List<String> frameworks = [
    'AgoraAiEchoCancellationExtension',
    'AgoraAiNoiseSuppressionExtension',
    'AgoraAudioBeautyExtension',
    'AgoraClearVisionExtension',
    'AgoraContentInspectExtension',
    'AgoraDrmLoaderExtension',
    'AgoraReplayKitExtension',
    'AgoraSpatialAudioExtension',
    'AgoraSuperResolutionExtension',
    'AgoraVideoQualityAnalyzerExtension',
    'AgoraVideoSegmentationExtension',
  ];

  static void podFileSetting() {
    final podFilePath = 'ios/Podfile';
    final pFile = File(podFilePath);
    String content = pFile.readAsStringSync();

    final hasCreated = content.contains(podFileStartFlag);
    if (hasCreated) {
      print('Podfile 声网优化配置已存在');
      return;
    }

    // 寻找  target.build_configurations.each do |config| 前面一行
    final titleStartSection = 'target.build_configurations.each';
    int index = content.indexOf(titleStartSection);
    if (index == -1) {
      throw Exception('无法找到$titleStartSection');
    }

    // 再寻找end
    final endReg = RegExp(r'end *?\n');
    index = content.indexOf(endReg, index);
    if (index == -1) {
      throw Exception('无法找到 target.build_configurations.each end');
    }
    // 寻找下一个end
    index = content.indexOf(endReg, index + 'end'.length);
    if (index == -1) {
      throw Exception('无法找到 end');
    }

    final podFileConfig = getPodFileContent();
    content = '${content.substring(0, index)}\n$podFileConfig\n    ${content.substring(index)}';

    pFile.writeAsStringSync(content);
    print('2. Podfile配置完成');
  }




  /// 创建或更新构建步骤
  static void addRufToBuildPhase() {
    final projectPath = 'ios/Runner.xcodeproj/project.pbxproj';
    final pFile = File(projectPath);
    if (!pFile.existsSync()) {
      throw Exception('项目文件不存在: $projectPath');
    }
    String content = pFile.readAsStringSync();


    String? existingUuid = findExistingBuildPhaseUuid(content);

    if (existingUuid != null) {
      print('Xcode构建已存在配置。buildPhase: $scriptName  UUID: $existingUuid');
      return;
    }

    // print('创建$rufComment构建步骤...');
    final id = IosUtil.getUuid();
    // print('生成新UUID: $id');

    final config = generateRuf(id, rufComment);
    content = IosUtil.addItemInBuildPhase(
        content,
        config,
        id,
        rufComment
    );

    pFile.writeAsStringSync(content);
    print('1. buildPhase已添加Removing Unnecessary Frameworks步骤');
  }


  static String getPodFileContent() {
    final frameworkList = frameworks
        .map((f) => '"$f"')
        .join(', ');

    return ''' 
      $podFileStartFlag
      # 需要标记弱链接的目标，请根据您的项目名称修改
      # 如果您的Flutter项目名不是"Runner"，请将"Pods-Runner"改为"Pods-您的项目名"
      targets_to_weaklink=['Pods-Runner', "agora_rtc_engine"]
  
      # 将 frameworks to weaklink 中列出的插件标记为弱链接的插件
      # 您可以根据自己的需求删除不需要的插件
      frameworks_to_weaklink=[$frameworkList]
  
      # 仅对指定目标应用更改
      next unless targets_to_weaklink.include?(target.name)
  
      # 执行弱链接设置
      target.build_configurations.each do |config|
        base_config_reference = config.base_configuration_reference
        unless base_config_reference.nil?
          xcconfig_path = base_config_reference.real_path
          xcconfig = File.read(xcconfig_path)
          frameworks_to_weaklink.each do |framework|
            xcconfig = xcconfig.gsub(/-framework "#{framework}"/, "-weak_framework \\"#{framework}\\"")
          end
          File.open(xcconfig_path, "w") { |file| file << xcconfig }
        end
      end
      # ************** 声网包体积处理 end ******************

    ''';
  }


  /// 生成Ruby脚本内容
  static String generateRubyScript() {
    final frameworkList = frameworks
        .map((f) => '\\"$f\\"')
        .join(', ');

    return '''\$stderr.puts \\"Removing Unnecessary Frameworks\\"
           # 此处 frameworks_to_weaklink 中列出的插件应与步骤 1 中相同
           frameworks_to_weaklink=[$frameworkList]
           for framework in frameworks_to_weaklink
               framework_path = \\"#{ENV['BUILT_PRODUCTS_DIR']}/#{ENV['FRAMEWORKS_FOLDER_PATH']}/#{framework}.framework\\"
               `rm -Rf \\"#{framework_path}\\"`
           end;
           ''';
  }


  /// 生成Removing Unnecessary Frameworks 配置
  static String generateRuf(String uuid, String comment) {
    final rubyScript = generateRubyScript();
    final configContent = '''{
			isa = PBXShellScriptBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			inputFileListPaths = (
			);
			inputPaths = (
			);
			name = "$scriptName";
			outputFileListPaths = (
			);
			outputPaths = (
			);
			runOnlyForDeploymentPostprocessing = 0;
			shellPath = /usr/bin/ruby;
			shellScript = "$rubyScript";
		};
		''';
    return IosUtil.createItemInBuildPhase(uuid, comment, configContent);
  }

  /// 查找现有的构建步骤UUID
  static String? findExistingBuildPhaseUuid(String content) {
    final regex = RegExp(r'(\w+) /\* Removing Unnecessary Frameworks \*/');
    final match = regex.firstMatch(content);
    return match?.group(1);
  }
  

}

