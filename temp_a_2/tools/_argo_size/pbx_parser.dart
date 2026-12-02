import 'dart:io';

/// PBX (Project Builder Xcode) 文件解析器
/// 用于结构化处理 iOS 项目文件 project.pbxproj
class PBXParser {
  final String content;

  PBXParser(this.content);

  /// 从文件创建解析器
  factory PBXParser.fromFile(String filePath) {
    final file = File(filePath);
    final content = file.readAsStringSync();
    return PBXParser(content);
  }

  /// 解析整个 PBX 文件结构
  PBXProject parse() {
    final project = PBXProject();

    // 解析各个 section
    project.objects = _parseObjectsSection();
    project.rootObject = _parseRootObject();

    return project;
  }

  /// 获取指定环境的构建配置
  static XCBuildConfiguration? getBuildConfiguration(PBXProject project, String environment, {bool isTest = false}) {
    final suffix = isTest ? '-TestEnv' : '-ProductEnv';
    final configName = environment + suffix;

    // 首先查找 Runner target 的配置列表
    final runnerTarget = project.objects.nativeTargets.firstWhere(
      (target) => target.name == 'Runner',
      orElse: () => PBXNativeTarget('', '', null),
    );

    if (runnerTarget.id.isNotEmpty && runnerTarget.buildConfigurationList != null) {
      final configList = project.objects.configurationLists.firstWhere(
        (list) => list.id == runnerTarget.buildConfigurationList,
        orElse: () => XCConfigurationList('', '', null),
      );

      if (configList.id.isNotEmpty) {
        for (final configId in configList.buildConfigurations) {
          final config = project.objects.buildConfigurations.firstWhere(
            (c) => c.id == configId,
            orElse: () => XCBuildConfiguration('', '', null),
          );
          if (config.id.isNotEmpty && config.comment == configName) {
            return config;
          }
        }
      }
    }

    // 如果没有找到，回退到原来的方法
    try {
      final exactMatch = project.objects.buildConfigurations.firstWhere(
        (config) => config.comment == configName
            && config.baseConfigurationReferenceComment != null
            && !(config.baseConfigurationReferenceComment?.contains('RunnerTests') ?? false),
      );
      return exactMatch;
    } catch (e) {
      // 没有找到精确匹配，继续查找
    }

    // 如果没有找到，可能是因为有多个同名配置，尝试查找非测试相关的配置
    final candidates = project.objects.buildConfigurations
        .where((config) => config.comment?.contains(configName) == true)
        .toList();

    if (candidates.isNotEmpty) {

      // 返回第一个非测试配置（如果存在的话）
      final nonTestConfigs = candidates.where((config) =>
          !config.comment!.contains('RunnerTests') &&
          !config.comment!.contains('TestTargetID')
      ).toList();

      print('xxxxxxx getBuildConfiguration 4 ${nonTestConfigs.length}');

      if (nonTestConfigs.isNotEmpty) {
        return nonTestConfigs.first;
      }

      // 如果都是测试配置，返回第一个
      return candidates.first;
    }

    return null;
  }

  /// 获取 Bundle ID
  static String? getBundleId(PBXProject project, String environment, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    return config?.getSetting<String>('PRODUCT_BUNDLE_IDENTIFIER');
  }

  /// 设置 Bundle ID
  static void setBundleId(PBXProject project, String environment, String bundleId, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    config?.setSetting('PRODUCT_BUNDLE_IDENTIFIER', bundleId);
  }

  /// 获取开发团队 ID
  static String? getDevelopmentTeam(PBXProject project, String environment, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    if (config == null) return null;

    // 先尝试 iOS 特定的设置
    final iosTeamId = config.getSetting<String>('DEVELOPMENT_TEAM[sdk=iphoneos*]');
    if (iosTeamId != null && iosTeamId.isNotEmpty) {
      return iosTeamId;
    }
    // 如果没有 iOS 特定设置或为空，尝试通用设置
    final generalTeamId = config.getSetting<String>('DEVELOPMENT_TEAM');
    if (generalTeamId != null && generalTeamId.isNotEmpty) {
      return generalTeamId;
    }

    // 如果都没有，返回 iOS 特定的设置（即使为空）
    return iosTeamId ?? generalTeamId;
  }

  /// 设置开发团队 ID
  static void setDevelopmentTeam(PBXProject project, String environment, String teamId, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    config?.setSetting('DEVELOPMENT_TEAM[sdk=iphoneos*]', teamId);
  }

  /// 获取配置文件
  static String? getProvisioningProfile(PBXProject project, String environment, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    if (config == null) return null;

    // 先尝试 iOS 特定的设置
    final iosProfile = config.getSetting<String>('PROVISIONING_PROFILE_SPECIFIER[sdk=iphoneos*]');
    if (iosProfile != null && iosProfile.isNotEmpty) {
      return iosProfile;
    }
    // 如果没有 iOS 特定设置或为空，尝试通用设置
    final generalProfile = config.getSetting<String>('PROVISIONING_PROFILE_SPECIFIER');
    if (generalProfile != null && generalProfile.isNotEmpty) {
      return generalProfile;
    }

    // 如果都没有，返回 iOS 特定的设置（即使为空）
    return iosProfile ?? generalProfile;
  }

  /// 设置配置文件
  static void setProvisioningProfile(PBXProject project, String environment, String profileName, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    config?.setSetting('PROVISIONING_PROFILE_SPECIFIER[sdk=iphoneos*]', profileName);
  }

  /// 获取所有构建配置
  static List<XCBuildConfiguration> getAllBuildConfigurations(PBXProject project) {
    return project.objects.buildConfigurations;
  }

  /// 根据名称查找构建配置
  static XCBuildConfiguration? findBuildConfigurationByName(PBXProject project, String name) {
    try {
      return project.objects.buildConfigurations.firstWhere(
        (config) => config.comment == name,
      );
    } catch (e) {
      return null;
    }
  }

  /// 获取应用图标名称
  static String? getAppIconName(PBXProject project, String environment, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    return config?.getSetting<String>('ASSETCATALOG_COMPILER_APPICON_NAME');
  }

  /// 设置应用图标名称
  static void setAppIconName(PBXProject project, String environment, String iconName, {bool isTest = false}) {
    final config = getBuildConfiguration(project, environment, isTest: isTest);
    config?.setSetting('ASSETCATALOG_COMPILER_APPICON_NAME', iconName);
  }

  /// 将项目重新生成为 PBX 文件内容
  static String regeneratePBXContent(PBXProject project) {
    final buffer = StringBuffer();

    // 文件头
    buffer.writeln('// !\$*UTF8*\$!');
    buffer.writeln('{');

    // archiveVersion 和 objectVersion
    buffer.writeln('\tarchiveVersion = 1;');
    buffer.writeln('\tclasses = {');
    buffer.writeln('\t};');
    buffer.writeln('\tobjectVersion = 54;');

    // objects section
    buffer.writeln('\tobjects = {');
    _regenerateObjectsSection(project, buffer);

    // 结束 objects
    buffer.writeln('\t};');

    // rootObject
    buffer.writeln('\trootObject = ${project.rootObject} /* Project object */;');

    // 结束文件
    buffer.writeln('}');

    return buffer.toString();
  }

  /// 重新生成 objects section
  static void _regenerateObjectsSection(PBXProject project, StringBuffer buffer) {
    final objects = project.objects;

    // PBXBuildFile section
    if (objects.buildFiles.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('/* Begin PBXBuildFile section */');
      for (final obj in objects.buildFiles) {
        _regenerateObject(obj, buffer);
      }
      buffer.writeln('/* End PBXBuildFile section */');
    }

    // PBXFileReference section
    if (objects.fileReferences.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('/* Begin PBXFileReference section */');
      for (final obj in objects.fileReferences) {
        _regenerateObject(obj, buffer);
      }
      buffer.writeln('/* End PBXFileReference section */');
    }

    // PBXGroup section
    if (objects.groups.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('/* Begin PBXGroup section */');
      for (final obj in objects.groups) {
        _regenerateObject(obj, buffer);
      }
      buffer.writeln('/* End PBXGroup section */');
    }

    // PBXProject section
    if (objects.project != null) {
      buffer.writeln('');
      buffer.writeln('/* Begin PBXProject section */');
      _regenerateObject(objects.project!, buffer);
      buffer.writeln('/* End PBXProject section */');
    }

    // PBXNativeTarget section
    if (objects.nativeTargets.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('/* Begin PBXNativeTarget section */');
      for (final obj in objects.nativeTargets) {
        _regenerateObject(obj, buffer);
      }
      buffer.writeln('/* End PBXNativeTarget section */');
    }

    // XCBuildConfiguration section
    if (objects.buildConfigurations.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('/* Begin XCBuildConfiguration section */');
      for (final obj in objects.buildConfigurations) {
        _regenerateObject(obj, buffer);
      }
      buffer.writeln('/* End XCBuildConfiguration section */');
    }

    // XCConfigurationList section
    if (objects.configurationLists.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('/* Begin XCConfigurationList section */');
      for (final obj in objects.configurationLists) {
        _regenerateObject(obj, buffer);
      }
      buffer.writeln('/* End XCConfigurationList section */');
    }

    // 其他 sections 可以后续添加...
  }

  /// 重新生成单个对象
  static void _regenerateObject(PBXObject obj, StringBuffer buffer) {
    final comment = obj.comment != null ? ' /* ${obj.comment} */' : '';
    buffer.writeln('\t\t${obj.id}$comment = {');

    // 根据对象类型生成内容
    switch (obj.isa) {
      case 'PBXBuildFile':
        _regeneratePBXBuildFile(obj as PBXBuildFile, buffer);
        break;
      case 'PBXFileReference':
        _regeneratePBXFileReference(obj as PBXFileReference, buffer);
        break;
      case 'PBXGroup':
        _regeneratePBXGroup(obj as PBXGroup, buffer);
        break;
      case 'PBXProject':
        _regeneratePBXProject(obj as PBXProjectObject, buffer);
        break;
      case 'PBXNativeTarget':
        _regeneratePBXNativeTarget(obj as PBXNativeTarget, buffer);
        break;
      case 'XCBuildConfiguration':
        _regenerateXCBuildConfiguration(obj as XCBuildConfiguration, buffer);
        break;
      case 'XCConfigurationList':
        _regenerateXCConfigurationList(obj as XCConfigurationList, buffer);
        break;
      default:
        // 对于未实现的类型，暂时跳过
        break;
    }

    buffer.writeln('\t\t};');
  }

  /// 重新生成 PBXBuildFile
  static void _regeneratePBXBuildFile(PBXBuildFile obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = PBXBuildFile;');
    if (obj.fileRef != null) {
      buffer.writeln('\t\t\tfileRef = ${obj.fileRef};');
    }
  }

  /// 重新生成 PBXFileReference
  static void _regeneratePBXFileReference(PBXFileReference obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = PBXFileReference;');
    if (obj.lastKnownFileType != null) {
      buffer.writeln('\t\t\tlastKnownFileType = ${obj.lastKnownFileType};');
    }
    if (obj.path != null) {
      buffer.writeln('\t\t\tpath = ${obj.path};');
    }
    if (obj.sourceTree != null) {
      buffer.writeln('\t\t\tsourceTree = ${obj.sourceTree};');
    }
  }

  /// 重新生成 PBXGroup
  static void _regeneratePBXGroup(PBXGroup obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = PBXGroup;');
    if (obj.name != null) {
      buffer.writeln('\t\t\tname = ${obj.name};');
    }
    if (obj.path != null) {
      buffer.writeln('\t\t\tpath = ${obj.path};');
    }
    if (obj.sourceTree != null) {
      buffer.writeln('\t\t\tsourceTree = ${obj.sourceTree};');
    }
    if (obj.children.isNotEmpty) {
      buffer.writeln('\t\t\tchildren = (');
      for (final child in obj.children) {
        buffer.writeln('\t\t\t\t$child,');
      }
      buffer.writeln('\t\t\t);');
    }
    if (obj.buildConfigurationList != null) {
      buffer.writeln('\t\t\tbuildConfigurationList = ${obj.buildConfigurationList};');
    }
  }

  /// 重新生成 PBXProject
  static void _regeneratePBXProject(PBXProjectObject obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = PBXProject;');
    if (obj.attributes.isNotEmpty) {
      buffer.writeln('\t\t\tattributes = {');
      _regenerateAttributes(obj.attributes, buffer, '\t\t\t\t');
      buffer.writeln('\t\t\t};');
    }
    if (obj.buildConfigurationList != null) {
      buffer.writeln('\t\t\tbuildConfigurationList = ${obj.buildConfigurationList};');
    }
    if (obj.compatibilityVersion != null) {
      buffer.writeln('\t\t\tcompatibilityVersion = "${obj.compatibilityVersion}";');
    }
    if (obj.developmentRegion != null) {
      buffer.writeln('\t\t\tdevelopmentRegion = ${obj.developmentRegion};');
    }
    if (obj.hasScannedForEncodings != null) {
      buffer.writeln('\t\t\thasScannedForEncodings = ${obj.hasScannedForEncodings};');
    }
    if (obj.knownRegions.isNotEmpty) {
      buffer.writeln('\t\t\tknownRegions = (');
      for (final region in obj.knownRegions) {
        buffer.writeln('\t\t\t\t"$region",');
      }
      buffer.writeln('\t\t\t);');
    }
    if (obj.mainGroup != null) {
      buffer.writeln('\t\t\tmainGroup = ${obj.mainGroup};');
    }
    if (obj.productRefGroup != null) {
      buffer.writeln('\t\t\tproductRefGroup = ${obj.productRefGroup};');
    }
    if (obj.projectDirPath != null) {
      buffer.writeln('\t\t\tprojectDirPath = "${obj.projectDirPath}";');
    }
    if (obj.projectRoot != null) {
      buffer.writeln('\t\t\tprojectRoot = "${obj.projectRoot}";');
    }
    if (obj.targets.isNotEmpty) {
      buffer.writeln('\t\t\ttargets = (');
      for (final target in obj.targets) {
        buffer.writeln('\t\t\t\t$target,');
      }
      buffer.writeln('\t\t\t);');
    }
  }

  /// 重新生成 PBXNativeTarget
  static void _regeneratePBXNativeTarget(PBXNativeTarget obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = PBXNativeTarget;');
    if (obj.name != null) {
      buffer.writeln('\t\t\tname = ${obj.name};');
    }
    if (obj.productName != null) {
      buffer.writeln('\t\t\tproductName = ${obj.productName};');
    }
    if (obj.productType != null) {
      buffer.writeln('\t\t\tproductType = ${obj.productType};');
    }
    if (obj.productReference != null) {
      buffer.writeln('\t\t\tproductReference = ${obj.productReference};');
    }
    if (obj.buildConfigurationList != null) {
      buffer.writeln('\t\t\tbuildConfigurationList = ${obj.buildConfigurationList};');
    }
    if (obj.buildPhases.isNotEmpty) {
      buffer.writeln('\t\t\tbuildPhases = (');
      for (final phase in obj.buildPhases) {
        buffer.writeln('\t\t\t\t$phase,');
      }
      buffer.writeln('\t\t\t);');
    }
    if (obj.dependencies.isNotEmpty) {
      buffer.writeln('\t\t\tdependencies = (');
      for (final dep in obj.dependencies) {
        buffer.writeln('\t\t\t\t$dep,');
      }
      buffer.writeln('\t\t\t);');
    }
  }

  /// 重新生成 XCBuildConfiguration
  static void _regenerateXCBuildConfiguration(XCBuildConfiguration obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = XCBuildConfiguration;');
    if (obj.name != null) {
      buffer.writeln('\t\t\tname = ${obj.name};');
    }
    if (obj.buildSettings.isNotEmpty) {
      buffer.writeln('\t\t\tbuildSettings = {');
      _regenerateBuildSettings(obj.buildSettings, buffer, '\t\t\t\t');
      buffer.writeln('\t\t\t};');
    }
  }

  /// 重新生成 XCConfigurationList
  static void _regenerateXCConfigurationList(XCConfigurationList obj, StringBuffer buffer) {
    buffer.writeln('\t\t\tisa = XCConfigurationList;');
    if (obj.buildConfigurations.isNotEmpty) {
      buffer.writeln('\t\t\tbuildConfigurations = (');
      for (final config in obj.buildConfigurations) {
        buffer.writeln('\t\t\t\t$config,');
      }
      buffer.writeln('\t\t\t);');
    }
    if (obj.defaultConfigurationName != null) {
      buffer.writeln('\t\t\tdefaultConfigurationIsVisible = 0;');
      buffer.writeln('\t\t\tdefaultConfigurationName = "${obj.defaultConfigurationName}";');
    }
  }

  /// 重新生成 attributes
  static void _regenerateAttributes(Map<String, dynamic> attributes, StringBuffer buffer, String indent) {
    for (final entry in attributes.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is Map<String, dynamic>) {
        buffer.writeln('$indent$key = {');
        _regenerateAttributes(value, buffer, '$indent\t');
        buffer.writeln('$indent};');
      } else {
        buffer.writeln('$indent$key = $value;');
      }
    }
  }

  /// 重新生成 buildSettings
  static void _regenerateBuildSettings(Map<String, dynamic> settings, StringBuffer buffer, String indent) {
    for (final entry in settings.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is List<String>) {
        buffer.writeln('$indent$key = (');
        for (final item in value) {
          buffer.writeln('$indent\t"$item",');
        }
        buffer.writeln('$indent);');
      } else if (value is Map<String, String>) {
        buffer.writeln('$indent$key = {');
        for (final subEntry in value.entries) {
          buffer.writeln('$indent\t${subEntry.key} = "${subEntry.value}";');
        }
        buffer.writeln('$indent};');
      } else if (value is String) {
        buffer.writeln('$indent$key = "$value";');
      } else {
        buffer.writeln('$indent$key = $value;');
      }
    }
  }

  /// 解析 objects section
  PBXObjects _parseObjectsSection() {
    final objects = PBXObjects();

    // 提取 objects 部分
    final objectsStart = 'objects = {';
    final objectsEnd = '};';

    final startIndex = content.indexOf(objectsStart);
    final endIndex = content.lastIndexOf(objectsEnd);

    if (startIndex == -1 || endIndex == -1) {
      throw Exception('无法找到 objects section');
    }

    final objectsContent = content.substring(startIndex + objectsStart.length, endIndex);

    // 解析各个子 section
    objects.buildFiles = _parseSection<PBXBuildFile>(objectsContent, 'PBXBuildFile');
    objects.fileReferences = _parseSection<PBXFileReference>(objectsContent, 'PBXFileReference');
    objects.groups = _parseSection<PBXGroup>(objectsContent, 'PBXGroup');
    objects.project = _parseProjectSection(objectsContent);
    objects.nativeTargets = _parseSection<PBXNativeTarget>(objectsContent, 'PBXNativeTarget');
    objects.buildConfigurations = _parseSection<XCBuildConfiguration>(objectsContent, 'XCBuildConfiguration');
    objects.configurationLists = _parseSection<XCConfigurationList>(objectsContent, 'XCConfigurationList');
    objects.shellScriptBuildPhases = _parseSection<PBXShellScriptBuildPhase>(objectsContent, 'PBXShellScriptBuildPhase');
    objects.sourcesBuildPhases = _parseSection<PBXSourcesBuildPhase>(objectsContent, 'PBXSourcesBuildPhase');
    objects.frameworksBuildPhases = _parseSection<PBXFrameworksBuildPhase>(objectsContent, 'PBXFrameworksBuildPhase');
    objects.resourcesBuildPhases = _parseSection<PBXResourcesBuildPhase>(objectsContent, 'PBXResourcesBuildPhase');
    objects.copyFilesBuildPhases = _parseSection<PBXCopyFilesBuildPhase>(objectsContent, 'PBXCopyFilesBuildPhase');
    objects.variantGroups = _parseSection<PBXVariantGroup>(objectsContent, 'PBXVariantGroup');
    objects.containerItemProxies = _parseSection<PBXContainerItemProxy>(objectsContent, 'PBXContainerItemProxy');
    objects.targetDependencies = _parseSection<PBXTargetDependency>(objectsContent, 'PBXTargetDependency');

    return objects;
  }

  /// 通用 section 解析方法
  List<T> _parseSection<T extends PBXObject>(String content, String sectionName) {
    final sectionStart = '/* Begin $sectionName section */';
    final sectionEnd = '/* End $sectionName section */';

    final startIndex = content.indexOf(sectionStart);
    if (startIndex == -1) {
      return []; // 该 section 不存在
    }

    final endIndex = content.indexOf(sectionEnd, startIndex);
    if (endIndex == -1) {
      return [];
    }

    final sectionContent = content.substring(startIndex + sectionStart.length, endIndex);

    final objects = <T>[];
    final lines = sectionContent.split('\n');

    String? currentId;
    String? currentComment;
    final buffer = StringBuffer();

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      // 检查是否是对象开始行
      final idMatch = RegExp(r'^([A-F0-9]{24}) /\* (.+?) \*/ = \{').firstMatch(trimmed);
      if (idMatch != null) {
        // 保存之前的对象
        if (currentId != null && buffer.isNotEmpty) {
          objects.add(_createObject<T>(currentId, buffer.toString(), currentComment));
        }

        // 开始新对象
        currentId = idMatch.group(1)!;
        currentComment = idMatch.group(2)!;
        buffer.clear();
        buffer.writeln('{');
      } else if (trimmed == '};') {
        // 对象结束
        if (currentId != null) {
          buffer.writeln('};');
          objects.add(_createObject<T>(currentId, buffer.toString(), currentComment));
          currentId = null;
          currentComment = null;
          buffer.clear();
        }
      } else if (currentId != null) {
        buffer.writeln(line);
      }
    }

    return objects;
  }

  /// 创建具体类型的 PBX 对象
  T _createObject<T extends PBXObject>(String id, String content, String? comment) {
    final typeName = T.toString();
    switch (typeName) {
      case 'PBXBuildFile':
        return PBXBuildFile.fromContent(id, content, comment) as T;
      case 'PBXFileReference':
        return PBXFileReference.fromContent(id, content, comment) as T;
      case 'PBXGroup':
        return PBXGroup.fromContent(id, content, comment) as T;
      case 'PBXNativeTarget':
        return PBXNativeTarget.fromContent(id, content, comment) as T;
      case 'XCBuildConfiguration':
        return XCBuildConfiguration.fromContent(id, content, comment) as T;
      case 'XCConfigurationList':
        return XCConfigurationList.fromContent(id, content, comment) as T;
      case 'PBXShellScriptBuildPhase':
        return PBXShellScriptBuildPhase.fromContent(id, content, comment) as T;
      case 'PBXSourcesBuildPhase':
        return PBXSourcesBuildPhase.fromContent(id, content, comment) as T;
      case 'PBXFrameworksBuildPhase':
        return PBXFrameworksBuildPhase.fromContent(id, content, comment) as T;
      case 'PBXResourcesBuildPhase':
        return PBXResourcesBuildPhase.fromContent(id, content, comment) as T;
      case 'PBXCopyFilesBuildPhase':
        return PBXCopyFilesBuildPhase.fromContent(id, content, comment) as T;
      case 'PBXVariantGroup':
        return PBXVariantGroup.fromContent(id, content, comment) as T;
      case 'PBXContainerItemProxy':
        return PBXContainerItemProxy.fromContent(id, content, comment) as T;
      case 'PBXTargetDependency':
        return PBXTargetDependency.fromContent(id, content, comment) as T;
      default:
        throw Exception('不支持的 PBX 对象类型: $typeName');
    }
  }

  /// 解析 PBXProject section
  PBXProjectObject? _parseProjectSection(String content) {
    final sectionStart = '/* Begin PBXProject section */';
    final sectionEnd = '/* End PBXProject section */';

    final startIndex = content.indexOf(sectionStart);
    if (startIndex == -1) {
      return null; // 该 section 不存在
    }

    final endIndex = content.indexOf(sectionEnd, startIndex);
    if (endIndex == -1) {
      return null;
    }

    final sectionContent = content.substring(startIndex + sectionStart.length, endIndex);

    // 查找项目对象 - 处理嵌套括号
    final lines = sectionContent.split('\n');
    String? currentId;
    String? currentComment;
    final buffer = StringBuffer();
    int braceCount = 0;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      // 检查是否是对象开始行
      final idMatch = RegExp(r'^([A-F0-9]{24}) /\* (.+?) \*/ = \{').firstMatch(trimmed);
      if (idMatch != null && braceCount == 0) {
        // 开始新对象
        currentId = idMatch.group(1)!;
        currentComment = idMatch.group(2)!;
        buffer.clear();
        buffer.writeln('{');
        braceCount = 1; // 已经有一个 {
      } else if (currentId != null) {
        buffer.writeln(line);

        // 计算括号
        braceCount += '{'.allMatches(line).length;
        braceCount -= '}'.allMatches(line).length;

        // 检查对象是否结束
        if (braceCount == 0) {
          final objectContent = buffer.toString();
          return PBXProjectObject.fromContent(currentId, objectContent, currentComment);
        }
      }
    }

    return null;
  }

  /// 解析根对象 ID
  String _parseRootObject() {
    final rootMatch = RegExp(r'rootObject = ([A-F0-9]{24})').firstMatch(content);
    if (rootMatch == null) {
      throw Exception('无法找到 rootObject');
    }
    return rootMatch.group(1)!;
  }
}

/// PBX 项目根对象
class PBXProject {
  late String rootObject;
  late PBXObjects objects;

  /// 获取主项目目标 (Runner)
  PBXNativeTarget get mainTarget {
    return objects.nativeTargets.firstWhere(
      (target) => target.name == 'Runner',
      orElse: () => throw Exception('未找到 Runner target'),
    );
  }

  /// 获取测试目标 (RunnerTests)
  PBXNativeTarget? get testTarget {
    try {
      return objects.nativeTargets.firstWhere(
        (target) => target.name == 'RunnerTests',
      );
    } catch (e) {
      return null;
    }
  }

  /// 获取构建配置列表
  XCConfigurationList? get buildConfigurationList {
    final projectObj = objects.project;
    if (projectObj == null) return null;

    final configListId = projectObj.buildConfigurationList;
    if (configListId == null) return null;

    return objects.configurationLists.firstWhere(
      (config) => config.id == configListId,
      orElse: () => throw Exception('未找到构建配置列表'),
    );
  }
}

/// PBX Objects 容器
class PBXObjects {
  List<PBXBuildFile> buildFiles = [];
  List<PBXFileReference> fileReferences = [];
  List<PBXGroup> groups = [];
  PBXProjectObject? project;
  List<PBXNativeTarget> nativeTargets = [];
  List<XCBuildConfiguration> buildConfigurations = [];
  List<XCConfigurationList> configurationLists = [];
  List<PBXShellScriptBuildPhase> shellScriptBuildPhases = [];
  List<PBXSourcesBuildPhase> sourcesBuildPhases = [];
  List<PBXFrameworksBuildPhase> frameworksBuildPhases = [];
  List<PBXResourcesBuildPhase> resourcesBuildPhases = [];
  List<PBXCopyFilesBuildPhase> copyFilesBuildPhases = [];
  List<PBXVariantGroup> variantGroups = [];
  List<PBXContainerItemProxy> containerItemProxies = [];
  List<PBXTargetDependency> targetDependencies = [];
}

/// PBX 对象基类
abstract class PBXObject {
  String id;
  String isa;
  String? comment;

  PBXObject(this.id, this.isa, [this.comment]);

  /// 从内容字符串创建对象
  static T fromContent<T extends PBXObject>(String id, String content, String? comment) {
    // 解析 isa
    final isaMatch = RegExp(r'isa = ([^;]+);').firstMatch(content);
    if (isaMatch == null) {
      throw Exception('无法解析 isa: $content');
    }
    final isa = isaMatch.group(1)!;

    // 根据 isa 创建具体对象
    switch (isa) {
      case 'PBXBuildFile':
        return PBXBuildFile(id, isa, comment) as T;
      case 'PBXFileReference':
        return PBXFileReference(id, isa, comment) as T;
      case 'PBXGroup':
        return PBXGroup(id, isa, comment) as T;
      case 'PBXNativeTarget':
        return PBXNativeTarget(id, isa, comment) as T;
      case 'XCBuildConfiguration':
        return XCBuildConfiguration(id, isa, comment) as T;
      case 'XCConfigurationList':
        return XCConfigurationList(id, isa, comment) as T;
      case 'PBXShellScriptBuildPhase':
        return PBXShellScriptBuildPhase(id, isa, comment) as T;
      case 'PBXSourcesBuildPhase':
        return PBXSourcesBuildPhase(id, isa, comment) as T;
      case 'PBXFrameworksBuildPhase':
        return PBXFrameworksBuildPhase(id, isa, comment) as T;
      case 'PBXResourcesBuildPhase':
        return PBXResourcesBuildPhase(id, isa, comment) as T;
      case 'PBXCopyFilesBuildPhase':
        return PBXCopyFilesBuildPhase(id, isa, comment) as T;
      case 'PBXVariantGroup':
        return PBXVariantGroup(id, isa, comment) as T;
      case 'PBXContainerItemProxy':
        return PBXContainerItemProxy(id, isa, comment) as T;
      case 'PBXTargetDependency':
        return PBXTargetDependency(id, isa, comment) as T;
      default:
        throw Exception('未知的 isa 类型: $isa');
    }
  }
}

/// 构建文件对象
class PBXBuildFile extends PBXObject {
  String? fileRef;

  PBXBuildFile(super.id, super.isa, super.comment);

  static PBXBuildFile fromContent(String id, String content, String? comment) {
    final obj = PBXBuildFile(id, 'PBXBuildFile', comment);

    final fileRefMatch = RegExp(r'fileRef = ([A-F0-9]{24});').firstMatch(content);
    if (fileRefMatch != null) {
      obj.fileRef = fileRefMatch.group(1)!;
    }

    return obj;
  }
}

/// 文件引用对象
class PBXFileReference extends PBXObject {
  String? lastKnownFileType;
  String? path;
  String? sourceTree;

  PBXFileReference(super.id, super.isa, super.comment);

  static PBXFileReference fromContent(String id, String content, String? comment) {
    final obj = PBXFileReference(id, 'PBXFileReference', comment);

    final fileTypeMatch = RegExp(r'lastKnownFileType = ([^;]+);').firstMatch(content);
    if (fileTypeMatch != null) {
      obj.lastKnownFileType = _unquote(fileTypeMatch.group(1)!);
    }

    final pathMatch = RegExp(r'path = ([^;]+);').firstMatch(content);
    if (pathMatch != null) {
      obj.path = _unquote(pathMatch.group(1)!);
    }

    final sourceTreeMatch = RegExp(r'sourceTree = ([^;]+);').firstMatch(content);
    if (sourceTreeMatch != null) {
      obj.sourceTree = _unquote(sourceTreeMatch.group(1)!);
    }

    return obj;
  }
}

/// PBX 项目对象
class PBXProjectObject extends PBXObject {
  Map<String, dynamic> attributes = {};
  String? buildConfigurationList;
  String? compatibilityVersion;
  String? developmentRegion;
  int? hasScannedForEncodings;
  List<String> knownRegions = [];
  String? mainGroup;
  String? productRefGroup;
  String? projectDirPath;
  String? projectRoot;
  List<String> targets = [];

  PBXProjectObject(super.id, super.isa, super.comment);

  static PBXProjectObject fromContent(String id, String content, String? comment) {
    final obj = PBXProjectObject(id, 'PBXProject', comment);

    // 移除外层括号
    final cleanContent = content.replaceAll(RegExp(r'^\{|\};$'), '').trim();

    final configListMatch = RegExp(r'buildConfigurationList = ([A-F0-9]{24})').firstMatch(cleanContent);
    if (configListMatch != null) {
      obj.buildConfigurationList = configListMatch.group(1)!;
    }

    final compatibilityMatch = RegExp(r'compatibilityVersion = ([^;]+);').firstMatch(cleanContent);
    if (compatibilityMatch != null) {
      obj.compatibilityVersion = _unquote(compatibilityMatch.group(1)!);
    }

    final developmentMatch = RegExp(r'developmentRegion = ([^;]+);').firstMatch(cleanContent);
    if (developmentMatch != null) {
      obj.developmentRegion = _unquote(developmentMatch.group(1)!);
    }

    final scannedMatch = RegExp(r'hasScannedForEncodings = (\d+);').firstMatch(cleanContent);
    if (scannedMatch != null) {
      obj.hasScannedForEncodings = int.parse(scannedMatch.group(1)!);
    }

    final regionsMatch = RegExp(r'knownRegions = \(([^)]*)\);', multiLine: true).firstMatch(cleanContent);
    if (regionsMatch != null) {
      final regionsStr = regionsMatch.group(1)!;
      final regions = RegExp(r'"([^"]*)"').allMatches(regionsStr);
      obj.knownRegions = regions.map((m) => m.group(1)!).toList();
    }

    final mainGroupMatch = RegExp(r'mainGroup = ([A-F0-9]{24});').firstMatch(cleanContent);
    if (mainGroupMatch != null) {
      obj.mainGroup = mainGroupMatch.group(1)!;
    }

    final productRefMatch = RegExp(r'productRefGroup = ([A-F0-9]{24});').firstMatch(cleanContent);
    if (productRefMatch != null) {
      obj.productRefGroup = productRefMatch.group(1)!;
    }

    final dirPathMatch = RegExp(r'projectDirPath = ([^;]+);').firstMatch(cleanContent);
    if (dirPathMatch != null) {
      obj.projectDirPath = _unquote(dirPathMatch.group(1)!);
    }

    final rootMatch = RegExp(r'projectRoot = ([^;]+);').firstMatch(cleanContent);
    if (rootMatch != null) {
      obj.projectRoot = _unquote(rootMatch.group(1)!);
    }

    final targetsMatch = RegExp(r'targets = \(([^)]*)\);', multiLine: true).firstMatch(cleanContent);
    if (targetsMatch != null) {
      final targetsStr = targetsMatch.group(1)!;
      final targetIds = RegExp(r'([A-F0-9]{24})').allMatches(targetsStr);
      obj.targets = targetIds.map((m) => m.group(1)!).toList();
    }

    // 解析 attributes - 需要特殊处理嵌套结构
    final attributesMatch = RegExp(r'attributes = \{([^}]*)\};', multiLine: true, dotAll: true).firstMatch(cleanContent);
    if (attributesMatch != null) {
      final attributesContent = attributesMatch.group(1)!;
      obj.attributes = _parseAttributes(attributesContent);
    }

    return obj;
  }
}

/// 分组对象
class PBXGroup extends PBXObject {
  String? name;
  String? path;
  String? sourceTree;
  List<String> children = [];
  String? buildConfigurationList;

  PBXGroup(super.id, super.isa, super.comment);

  static PBXGroup fromContent(String id, String content, String? comment) {
    final obj = PBXGroup(id, 'PBXGroup', comment);

    final nameMatch = RegExp(r'name = ([^;]+);').firstMatch(content);
    if (nameMatch != null) {
      obj.name = _unquote(nameMatch.group(1)!);
    }

    final pathMatch = RegExp(r'path = ([^;]+);').firstMatch(content);
    if (pathMatch != null) {
      obj.path = _unquote(pathMatch.group(1)!);
    }

    final sourceTreeMatch = RegExp(r'sourceTree = ([^;]+);').firstMatch(content);
    if (sourceTreeMatch != null) {
      obj.sourceTree = _unquote(sourceTreeMatch.group(1)!);
    }

    final childrenMatch = RegExp(r'children = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (childrenMatch != null) {
      final childrenStr = childrenMatch.group(1)!;
      final childIds = RegExp(r'([A-F0-9]{24})').allMatches(childrenStr);
      obj.children = childIds.map((m) => m.group(1)!).toList();
    }

    final configListMatch = RegExp(r'buildConfigurationList = ([A-F0-9]{24});').firstMatch(content);
    if (configListMatch != null) {
      obj.buildConfigurationList = configListMatch.group(1)!;
    }

    return obj;
  }
}

/// 原生目标对象
class PBXNativeTarget extends PBXObject {
  String? name;
  String? productName;
  String? productType;
  String? productReference;
  String? buildConfigurationList;
  List<String> buildPhases = [];
  List<String> dependencies = [];

  PBXNativeTarget(super.id, super.isa, super.comment);

  static PBXNativeTarget fromContent(String id, String content, String? comment) {
    final obj = PBXNativeTarget(id, 'PBXNativeTarget', comment);

    final nameMatch = RegExp(r'name = ([^;]+);').firstMatch(content);
    if (nameMatch != null) {
      obj.name = _unquote(nameMatch.group(1)!);
    }

    final productNameMatch = RegExp(r'productName = ([^;]+);').firstMatch(content);
    if (productNameMatch != null) {
      obj.productName = _unquote(productNameMatch.group(1)!);
    }

    final productTypeMatch = RegExp(r'productType = ([^;]+);').firstMatch(content);
    if (productTypeMatch != null) {
      obj.productType = _unquote(productTypeMatch.group(1)!);
    }

    final productRefMatch = RegExp(r'productReference = ([A-F0-9]{24});').firstMatch(content);
    if (productRefMatch != null) {
      obj.productReference = productRefMatch.group(1)!;
    }

    final configListMatch = RegExp(r'buildConfigurationList = ([A-F0-9]{24});').firstMatch(content);
    if (configListMatch != null) {
      obj.buildConfigurationList = configListMatch.group(1)!;
    }

    final buildPhasesMatch = RegExp(r'buildPhases = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (buildPhasesMatch != null) {
      final phasesStr = buildPhasesMatch.group(1)!;
      final phaseIds = RegExp(r'([A-F0-9]{24})').allMatches(phasesStr);
      obj.buildPhases = phaseIds.map((m) => m.group(1)!).toList();
    }

    final dependenciesMatch = RegExp(r'dependencies = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (dependenciesMatch != null) {
      final depsStr = dependenciesMatch.group(1)!;
      final depIds = RegExp(r'([A-F0-9]{24})').allMatches(depsStr);
      obj.dependencies = depIds.map((m) => m.group(1)!).toList();
    }

    return obj;
  }
}

/// 构建配置对象
class XCBuildConfiguration extends PBXObject {
  String? name;
  String? baseConfigurationReference;
  String? baseConfigurationReferenceComment;
  Map<String, dynamic> buildSettings = {};

  XCBuildConfiguration(super.id, super.isa, super.comment);

  static XCBuildConfiguration fromContent(String id, String content, String? comment) {
    final obj = XCBuildConfiguration(id, 'XCBuildConfiguration', comment);

    final nameMatch = RegExp(r'name = ([^;]+);').firstMatch(content);
    if (nameMatch != null) {
      obj.name = _unquote(nameMatch.group(1)!);
    }

    // 解析 baseConfigurationReference
    // 格式可能为:
    // baseConfigurationReference = 391CE4E8E7023C1255274633 /* Pods-RunnerTests.debug-testenv.xcconfig */;
    // baseConfigurationReference=391CE4E8E7023C1255274633 /* Pods-RunnerTests.debug-testenv.xcconfig */;
    // baseConfigurationReference  =  391CE4E8E7023C1255274633 /* Pods-RunnerTests.debug-testenv.xcconfig */;
    final baseConfigMatch = RegExp(r'baseConfigurationReference\s*=\s*([A-F0-9]{24})(\s*/\*\s*([^\*]+)\s*\*/)?').firstMatch(content);
    if (baseConfigMatch != null) {
      obj.baseConfigurationReference = baseConfigMatch.group(1);
      if (baseConfigMatch.groupCount >= 3 && baseConfigMatch.group(3) != null) {
        obj.baseConfigurationReferenceComment = baseConfigMatch.group(3)!.trim();
      }
    }

    // 解析 buildSettings
    final settingsStart = 'buildSettings = {';
    final settingsEnd = '};';

    final startIndex = content.indexOf(settingsStart);
    if (startIndex != -1) {
      final endIndex = content.indexOf(settingsEnd, startIndex);
      if (endIndex != -1) {
        final settingsContent = content.substring(startIndex + settingsStart.length, endIndex);
        obj.buildSettings = _parseBuildSettings(settingsContent);
      }
    }

    return obj;
  }

  /// 获取构建设置值
  T? getSetting<T>(String key) {
    // 首先尝试精确匹配
    if (buildSettings.containsKey(key)) {
      return buildSettings[key] as T?;
    }

    // 对于 iOS 特定的键，尝试带引号的版本
    final quotedKey = '"$key"';
    if (buildSettings.containsKey(quotedKey)) {
      return buildSettings[quotedKey] as T?;
    }

    // 对于特殊键，尝试不同的变体
    if (key == 'DEVELOPMENT_TEAM[sdk=iphoneos*]') {
      // 尝试带引号和空格的版本
      const spacedKey = '"DEVELOPMENT_TEAM[sdk = iphoneos*]"';
      if (buildSettings.containsKey(spacedKey)) {
        return buildSettings[spacedKey] as T?;
      }
    }

    if (key == 'PROVISIONING_PROFILE_SPECIFIER[sdk=iphoneos*]') {
      // 尝试带引号和空格的版本
      const spacedKey = '"PROVISIONING_PROFILE_SPECIFIER[sdk = iphoneos*]"';
      if (buildSettings.containsKey(spacedKey)) {
        return buildSettings[spacedKey] as T?;
      }
    }


    return null;
  }

  /// 设置构建设置值
  void setSetting(String key, dynamic value) {
    buildSettings[key] = value;
  }
}

/// 配置列表对象
class XCConfigurationList extends PBXObject {
  List<String> buildConfigurations = [];
  String? defaultConfigurationName;

  XCConfigurationList(super.id, super.isa, super.comment);

  static XCConfigurationList fromContent(String id, String content, String? comment) {
    final obj = XCConfigurationList(id, 'XCConfigurationList', comment);

    final configsMatch = RegExp(r'buildConfigurations = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (configsMatch != null) {
      final configsStr = configsMatch.group(1)!;
      final configIds = RegExp(r'([A-F0-9]{24})').allMatches(configsStr);
      obj.buildConfigurations = configIds.map((m) => m.group(1)!).toList();
    }

    final defaultMatch = RegExp(r'defaultConfigurationName = ([^;]+);').firstMatch(content);
    if (defaultMatch != null) {
      obj.defaultConfigurationName = _unquote(defaultMatch.group(1)!);
    }

    return obj;
  }
}

/// Shell 脚本构建阶段
class PBXShellScriptBuildPhase extends PBXObject {
  String? name;
  String? shellScript;

  PBXShellScriptBuildPhase(super.id, super.isa, super.comment);

  static PBXShellScriptBuildPhase fromContent(String id, String content, String? comment) {
    final obj = PBXShellScriptBuildPhase(id, 'PBXShellScriptBuildPhase', comment);

    final nameMatch = RegExp(r'name = ([^;]+);').firstMatch(content);
    if (nameMatch != null) {
      obj.name = _unquote(nameMatch.group(1)!);
    }

    final scriptMatch = RegExp(r'shellScript = ([^;]+);').firstMatch(content);
    if (scriptMatch != null) {
      obj.shellScript = _unquote(scriptMatch.group(1)!);
    }

    return obj;
  }
}

/// 源代码构建阶段
class PBXSourcesBuildPhase extends PBXObject {
  List<String> files = [];

  PBXSourcesBuildPhase(super.id, super.isa, super.comment);

  static PBXSourcesBuildPhase fromContent(String id, String content, String? comment) {
    final obj = PBXSourcesBuildPhase(id, 'PBXSourcesBuildPhase', comment);

    final filesMatch = RegExp(r'files = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (filesMatch != null) {
      final filesStr = filesMatch.group(1)!;
      final fileIds = RegExp(r'([A-F0-9]{24})').allMatches(filesStr);
      obj.files = fileIds.map((m) => m.group(1)!).toList();
    }

    return obj;
  }
}

/// 框架构建阶段
class PBXFrameworksBuildPhase extends PBXObject {
  List<String> files = [];

  PBXFrameworksBuildPhase(super.id, super.isa, super.comment);

  static PBXFrameworksBuildPhase fromContent(String id, String content, String? comment) {
    final obj = PBXFrameworksBuildPhase(id, 'PBXFrameworksBuildPhase', comment);

    final filesMatch = RegExp(r'files = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (filesMatch != null) {
      final filesStr = filesMatch.group(1)!;
      final fileIds = RegExp(r'([A-F0-9]{24})').allMatches(filesStr);
      obj.files = fileIds.map((m) => m.group(1)!).toList();
    }

    return obj;
  }
}

/// 资源构建阶段
class PBXResourcesBuildPhase extends PBXObject {
  List<String> files = [];

  PBXResourcesBuildPhase(super.id, super.isa, super.comment);

  static PBXResourcesBuildPhase fromContent(String id, String content, String? comment) {
    final obj = PBXResourcesBuildPhase(id, 'PBXResourcesBuildPhase', comment);

    final filesMatch = RegExp(r'files = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (filesMatch != null) {
      final filesStr = filesMatch.group(1)!;
      final fileIds = RegExp(r'([A-F0-9]{24})').allMatches(filesStr);
      obj.files = fileIds.map((m) => m.group(1)!).toList();
    }

    return obj;
  }
}

/// 复制文件构建阶段
class PBXCopyFilesBuildPhase extends PBXObject {
  List<String> files = [];

  PBXCopyFilesBuildPhase(super.id, super.isa, super.comment);

  static PBXCopyFilesBuildPhase fromContent(String id, String content, String? comment) {
    final obj = PBXCopyFilesBuildPhase(id, 'PBXCopyFilesBuildPhase', comment);

    final filesMatch = RegExp(r'files = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (filesMatch != null) {
      final filesStr = filesMatch.group(1)!;
      final fileIds = RegExp(r'([A-F0-9]{24})').allMatches(filesStr);
      obj.files = fileIds.map((m) => m.group(1)!).toList();
    }

    return obj;
  }
}

/// 变体组
class PBXVariantGroup extends PBXObject {
  String? name;
  List<String> children = [];

  PBXVariantGroup(super.id, super.isa, super.comment);

  static PBXVariantGroup fromContent(String id, String content, String? comment) {
    final obj = PBXVariantGroup(id, 'PBXVariantGroup', comment);

    final nameMatch = RegExp(r'name = ([^;]+);').firstMatch(content);
    if (nameMatch != null) {
      obj.name = _unquote(nameMatch.group(1)!);
    }

    final childrenMatch = RegExp(r'children = \(([^)]*)\);', multiLine: true).firstMatch(content);
    if (childrenMatch != null) {
      final childrenStr = childrenMatch.group(1)!;
      final childIds = RegExp(r'([A-F0-9]{24})').allMatches(childrenStr);
      obj.children = childIds.map((m) => m.group(1)!).toList();
    }

    return obj;
  }
}

/// 容器项目代理
class PBXContainerItemProxy extends PBXObject {
  String? containerPortal;
  int? proxyType;
  String? remoteGlobalIDString;
  String? remoteInfo;

  PBXContainerItemProxy(super.id, super.isa, super.comment);

  static PBXContainerItemProxy fromContent(String id, String content, String? comment) {
    final obj = PBXContainerItemProxy(id, 'PBXContainerItemProxy', comment);

    final containerMatch = RegExp(r'containerPortal = ([A-F0-9]{24});').firstMatch(content);
    if (containerMatch != null) {
      obj.containerPortal = containerMatch.group(1)!;
    }

    final proxyTypeMatch = RegExp(r'proxyType = (\d+);').firstMatch(content);
    if (proxyTypeMatch != null) {
      obj.proxyType = int.parse(proxyTypeMatch.group(1)!);
    }

    final remoteIdMatch = RegExp(r'remoteGlobalIDString = ([A-F0-9]{24});').firstMatch(content);
    if (remoteIdMatch != null) {
      obj.remoteGlobalIDString = remoteIdMatch.group(1)!;
    }

    final remoteInfoMatch = RegExp(r'remoteInfo = ([^;]+);').firstMatch(content);
    if (remoteInfoMatch != null) {
      obj.remoteInfo = _unquote(remoteInfoMatch.group(1)!);
    }

    return obj;
  }
}

/// 目标依赖
class PBXTargetDependency extends PBXObject {
  String? target;
  String? targetProxy;

  PBXTargetDependency(super.id, super.isa, super.comment);

  static PBXTargetDependency fromContent(String id, String content, String? comment) {
    final obj = PBXTargetDependency(id, 'PBXTargetDependency', comment);

    final targetMatch = RegExp(r'target = ([A-F0-9]{24});').firstMatch(content);
    if (targetMatch != null) {
      obj.target = targetMatch.group(1)!;
    }

    final targetProxyMatch = RegExp(r'targetProxy = ([A-F0-9]{24});').firstMatch(content);
    if (targetProxyMatch != null) {
      obj.targetProxy = targetProxyMatch.group(1)!;
    }

    return obj;
  }
}

/// 解析 attributes
Map<String, dynamic> _parseAttributes(String content) {
  final attributes = <String, dynamic>{};
  final lines = content.split('\n');

  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;

    final kvMatch = RegExp(r'^([^=]+)\s*=\s*(.+);$').firstMatch(trimmed);
    if (kvMatch != null) {
      final key = kvMatch.group(1)!.trim();
      final value = kvMatch.group(2)!.trim();
      attributes[key] = _parseValue(value);
    }
  }

  return attributes;
}

/// 工具函数：去除引号
String _unquote(String value) {
  if (value.startsWith('"') && value.endsWith('"')) {
    return value.substring(1, value.length - 1);
  }
  return value;
}

/// 解析构建设置
Map<String, dynamic> _parseBuildSettings(String content) {
  final settings = <String, dynamic>{};
  final lines = content.split('\n');

  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('//')) continue;

    // 处理键值对
    final eqIndex = trimmed.indexOf(' = ');
    if (eqIndex != -1 && trimmed.endsWith(';')) {
      final key = trimmed.substring(0, eqIndex).trim();
      final value = trimmed.substring(eqIndex + 3, trimmed.length - 1).trim();
      settings[key] = _parseValue(value);
    }
  }

  return settings;
}

/// 解析简单值
dynamic _parseValue(String value) {
  if (value == 'YES') return true;
  if (value == 'NO') return false;
  if (RegExp(r'^\d+$').hasMatch(value)) return int.parse(value);
  if (value.startsWith('"') && value.endsWith('"')) {
    return value.substring(1, value.length - 1);
  }
  return value;
}

/// 解析数组值
List<String> _parseArrayValue(String value) {
  final items = <String>[];
  final content = value.substring(1, value.length - 1); // 移除括号
  final parts = content.split(',');

  for (final part in parts) {
    final trimmed = part.trim();
    if (trimmed.isNotEmpty) {
      items.add(_unquote(trimmed));
    }
  }

  return items;
}

/// 解析字典值
Map<String, String> _parseDictValue(String value) {
  final dict = <String, String>{};
  final content = value.substring(1, value.length - 1); // 移除大括号
  final lines = content.split('\n');

  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;

    final kvMatch = RegExp(r'^([^=]+)\s*=\s*"([^"]*)";$').firstMatch(trimmed);
    if (kvMatch != null) {
      dict[kvMatch.group(1)!.trim()] = kvMatch.group(2)!;
    }
  }

  return dict;
}
