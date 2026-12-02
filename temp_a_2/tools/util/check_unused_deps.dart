import 'dart:io';
import 'dart:async';

/// 检测项目中未使用的 Flutter 第三方库
///
/// 功能:
/// - 解析 pubspec.yaml 文件获取所有依赖
/// - 在项目中搜索每个依赖包的 import 语句
/// - 生成详细的使用情况报告
/// - 列出未被使用的第三方库
///
/// 使用示例:
/// ```dart
/// # 基本使用
/// dart tools/util/check_unused_deps.dart
/// 
/// # 详细模式（显示每个依赖的使用位置）
/// dart tools/util/check_unused_deps.dart --verbose
/// 
/// # 包括 dev_dependencies 检查
/// dart tools/util/check_unused_deps.dart --include-dev
/// 
/// # 使用 shell 脚本快捷方式
/// ./tools/check_unused.sh
/// ./tools/check_unused.sh --verbose
/// ```
///
/// 配置选项:
/// - --pubspec=path/to/pubspec.yaml  指定 pubspec.yaml 路径 (默认: pubspec.yaml)
/// - --dirs=dir1,dir2                指定搜索目录 (默认: lib,package)
/// - --verbose                       显示详细信息
/// - --include-dev                   包括 dev_dependencies 的检查
void main(List<String> args) async {
  // 显示帮助信息
  if (args.contains('--help') || args.contains('-h')) {
    _printHelp();
    return;
  }

  final config = _parseArguments(args);
  final checker = UnusedDepsChecker(
    pubspecPath: config.pubspecPath,
    searchDirs: config.searchDirs,
    excludeDirs: config.excludeDirs,
    verbose: config.verbose,
    includeDevDeps: config.includeDevDeps,
  );

  await checker.execute();
}

/// 打印帮助信息
void _printHelp() {
  print('🔍 Flutter 未使用依赖检查工具');
  print('');
  print('功能:');
  print('  - 解析 pubspec.yaml 文件获取所有依赖');
  print('  - 在项目中搜索每个依赖包的 import 语句');
  print('  - 生成详细的使用情况报告');
  print('  - 列出未被使用的第三方库');
  print('');
  print('用法:');
  print('  dart tools/util/check_unused_deps.dart [选项]');
  print('');
  print('选项:');
  print('  --help, -h                        显示帮助信息');
  print('  --pubspec=<path>                  指定 pubspec.yaml 路径 (默认: pubspec.yaml)');
  print('  --dirs=<dir1,dir2>                指定搜索目录 (默认: lib,package)');
  print('  --exclude=<dir1,dir2>             排除的目录 (默认: .dart_tool,build,.git,etc.)');
  print('  --verbose                         显示详细信息（包括每个依赖的使用位置）');
  print('  --include-dev                     包括 dev_dependencies 的检查');
  print('');
  print('示例:');
  print('  # 基本使用');
  print('  dart tools/util/check_unused_deps.dart');
  print('');
  print('  # 详细模式');
  print('  dart tools/util/check_unused_deps.dart --verbose');
  print('');
  print('  # 包括 dev 依赖');
  print('  dart tools/util/check_unused_deps.dart --include-dev');
  print('');
  print('  # 使用 shell 脚本快捷方式');
  print('  ./tools/check_unused.sh');
  print('  ./tools/check_unused.sh --verbose');
  print('');
}

/// 配置类
class CheckerConfig {
  final String pubspecPath;
  final List<String> searchDirs;
  final List<String> excludeDirs;
  final bool verbose;
  final bool includeDevDeps;

  CheckerConfig({
    required this.pubspecPath,
    required this.searchDirs,
    required this.excludeDirs,
    required this.verbose,
    required this.includeDevDeps,
  });
}

/// 解析命令行参数
CheckerConfig _parseArguments(List<String> args) {
  var pubspecPath = 'pubspec.yaml';
  var searchDirs = ['lib', 'package'];
  var excludeDirs = [
    '.dart_tool',
    'build',
    '.git',
    '.idea',
    'ios',
    'android',
    'windows',
    'linux',
    'macos',
    'web'
  ];
  var verbose = false;
  var includeDevDeps = false;

  for (final arg in args) {
    if (arg.startsWith('--pubspec=')) {
      pubspecPath = arg.substring('--pubspec='.length);
    } else if (arg.startsWith('--dirs=')) {
      searchDirs = arg.substring('--dirs='.length).split(',');
    } else if (arg.startsWith('--exclude=')) {
      excludeDirs = arg.substring('--exclude='.length).split(',');
    } else if (arg == '--verbose') {
      verbose = true;
    } else if (arg == '--include-dev') {
      includeDevDeps = true;
    }
  }

  return CheckerConfig(
    pubspecPath: pubspecPath,
    searchDirs: searchDirs,
    excludeDirs: excludeDirs,
    verbose: verbose,
    includeDevDeps: includeDevDeps,
  );
}

/// 依赖信息
class DependencyInfo {
  final String name;
  final bool isDevDep;
  int importCount = 0;
  final List<String> foundInFiles = [];

  DependencyInfo({
    required this.name,
    this.isDevDep = false,
  });
}

/// 未使用依赖检查器
class UnusedDepsChecker {
  final String pubspecPath;
  final List<String> searchDirs;
  final List<String> excludeDirs;
  final bool verbose;
  final bool includeDevDeps;

  // 需要忽略的内置依赖和配置关键字
  static final Set<String> _ignoredDeps = {
    'flutter',
    'flutter_test',
    'flutter_web_plugins',
    'flutter_localizations',
    'sdk',  // 这是配置关键字，不是依赖包
    'path', // 这是配置关键字，不是依赖包
  };

  UnusedDepsChecker({
    required this.pubspecPath,
    required this.searchDirs,
    required this.excludeDirs,
    required this.verbose,
    required this.includeDevDeps,
  });

  /// 执行检查
  Future<void> execute() async {
    final startTime = DateTime.now();

    print('🔍 开始检查未使用的第三方库...\n');

    // 1. 解析 pubspec.yaml
    print('📋 解析 $pubspecPath...');
    final dependencies = await _parsePubspec();

    if (dependencies.isEmpty) {
      print('❌ 未找到任何第三方依赖');
      return;
    }

    print('✅ 找到 ${dependencies.length} 个第三方依赖\n');

    // 2. 收集所有 Dart 文件
    print('📁 收集项目文件...');
    final files = await _collectFiles();
    print('✅ 找到 ${files.length} 个 Dart 文件\n');

    // 3. 搜索依赖使用情况
    print('🔎 检查依赖使用情况...\n');
    await _checkDependencyUsage(dependencies, files);

    // 4. 生成报告
    _generateReport(dependencies);

    final duration = DateTime.now().difference(startTime);
    print('\n⏱️  总耗时: ${duration.inMilliseconds}ms');
  }

  /// 解析 pubspec.yaml 文件
  Future<List<DependencyInfo>> _parsePubspec() async {
    final pubspecFile = File(pubspecPath);
    
    if (!await pubspecFile.exists()) {
      throw Exception('找不到 $pubspecPath 文件');
    }

    final content = await pubspecFile.readAsString();
    final lines = content.split('\n');
    final dependencies = <DependencyInfo>[];

    bool inDependencies = false;
    bool inDevDependencies = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      
      // 检测是否进入 dependencies 部分
      if (line.trim() == 'dependencies:') {
        inDependencies = true;
        inDevDependencies = false;
        continue;
      }
      
      // 检测是否进入 dev_dependencies 部分
      if (line.trim() == 'dev_dependencies:') {
        inDevDependencies = true;
        inDependencies = false;
        if (!includeDevDeps) {
          break; // 不检查 dev dependencies
        }
        continue;
      }

      // 检测是否离开 dependencies 部分
      if (line.isNotEmpty && !line.startsWith(' ') && !line.startsWith('\t')) {
        inDependencies = false;
        inDevDependencies = false;
      }

      // 解析依赖名称
      if ((inDependencies || inDevDependencies) && line.trim().isNotEmpty) {
        final trimmed = line.trim();
        
        // 跳过注释
        if (trimmed.startsWith('#')) continue;
        
        // 跳过空行和缩进行（这些是子配置）
        // 提取包名 (格式: "package_name:" 或 "package_name: version")
        final match = RegExp(r'^([a-z0-9_]+):').firstMatch(trimmed);
        if (match != null) {
          final depName = match.group(1)!;
          
          // 跳过内置依赖
          if (_ignoredDeps.contains(depName)) {
            if (verbose) {
              print('⏭️  跳过内置依赖: $depName');
            }
            continue;
          }

          // 检查下一行是否是 path: 或 sdk:（本地依赖）
          bool isLocalDep = false;
          if (i + 1 < lines.length) {
            final nextLine = lines[i + 1].trim();
            if (nextLine.startsWith('path:') || nextLine.startsWith('sdk:')) {
              // 如果是本地依赖，仍然检查（因为本地包也可能被使用）
              // 但是标记一下
              isLocalDep = true;
            }
          }

          dependencies.add(DependencyInfo(
            name: depName,
            isDevDep: inDevDependencies,
          ));

          if (verbose) {
            final localTag = isLocalDep ? ' (本地)' : '';
            print('📦 发现依赖: $depName ${inDevDependencies ? '(dev)' : ''}$localTag');
          }
        }
      }
    }

    return dependencies;
  }

  /// 收集所有需要检查的 Dart 文件
  Future<List<File>> _collectFiles() async {
    final files = <File>[];
    final projectRoot = Directory.current;

    for (final dirName in searchDirs) {
      final isAbsolutePath = dirName.startsWith('/');
      final dir = isAbsolutePath
          ? Directory(dirName)
          : Directory('${projectRoot.path}/$dirName');

      if (!await dir.exists()) {
        if (verbose) {
          print('⚠️  目录不存在: ${dir.path}');
        }
        continue;
      }

      if (verbose) {
        print('🔍 搜索目录: ${dir.path}');
      }

      await for (final entity
          in dir.list(recursive: true, followLinks: false)) {
        if (entity is File && _shouldProcessFile(entity)) {
          files.add(entity);
        }
      }
    }

    return files;
  }

  /// 判断是否应该处理该文件
  bool _shouldProcessFile(File file) {
    final path = file.path;

    // 检查是否在排除目录中
    for (final excludeDir in excludeDirs) {
      if (path.contains('/$excludeDir/') || path.contains('\\$excludeDir\\')) {
        return false;
      }
    }

    // 只处理 .dart 文件
    return path.endsWith('.dart');
  }

  /// 检查依赖使用情况
  Future<void> _checkDependencyUsage(
    List<DependencyInfo> dependencies,
    List<File> files,
  ) async {
    // 为每个依赖生成可能的搜索模式
    final searchPatterns = <String, List<String>>{};
    
    for (final dep in dependencies) {
      final patterns = <String>[
        // 标准的 package 导入格式
        'package:${dep.name}/',
        // 某些文档或配置中可能只写包名
        'package:${dep.name}"',
        'package:${dep.name}\'',
      ];
      
      // 处理包名的不同命名格式（下划线 vs 中划线）
      if (dep.name.contains('_')) {
        final altName = dep.name.replaceAll('_', '-');
        patterns.addAll([
          'package:$altName/',
          'package:$altName"',
          'package:$altName\'',
        ]);
      }
      if (dep.name.contains('-')) {
        final altName = dep.name.replaceAll('-', '_');
        patterns.addAll([
          'package:$altName/',
          'package:$altName"',
          'package:$altName\'',
        ]);
      }
      
      searchPatterns[dep.name] = patterns;
    }

    // 并发处理文件以提高性能
    const concurrency = 10;
    
    for (var i = 0; i < files.length; i += concurrency) {
      final batch = files.skip(i).take(concurrency);
      await Future.wait(
        batch.map((file) => _checkFileForDependencies(
          file,
          dependencies,
          searchPatterns,
        )),
      );
    }
  }

  /// 检查单个文件中的依赖使用
  Future<void> _checkFileForDependencies(
    File file,
    List<DependencyInfo> dependencies,
    Map<String, List<String>> searchPatterns,
  ) async {
    try {
      final content = await file.readAsString();
      
      for (final dep in dependencies) {
        final patterns = searchPatterns[dep.name]!;
        
        // 使用字符串包含检查，比正则表达式更快
        bool found = false;
        for (final pattern in patterns) {
          if (content.contains(pattern)) {
            found = true;
            break;
          }
        }
        
        if (found) {
          dep.importCount++;
          dep.foundInFiles.add(file.path);
          
          if (verbose) {
            print('✅ ${dep.name} 在 ${file.path} 中被使用');
          }
        }
      }
    } catch (e) {
      if (verbose) {
        print('⚠️  读取文件失败: ${file.path}, 错误: $e');
      }
    }
  }

  /// 生成检查报告
  void _generateReport(List<DependencyInfo> dependencies) {
    final unusedDeps = dependencies.where((d) => d.importCount == 0).toList();
    final usedDeps = dependencies.where((d) => d.importCount > 0).toList();

    print('=' * 60);
    print('📊 检查报告');
    print('=' * 60);
    print('');
    print('总依赖数: ${dependencies.length}');
    print('已使用: ${usedDeps.length}');
    print('未使用: ${unusedDeps.length}');
    print('');

    if (unusedDeps.isNotEmpty) {
      print('⚠️  未使用的依赖 (${unusedDeps.length}):');
      print('-' * 60);
      for (final dep in unusedDeps) {
        final devTag = dep.isDevDep ? ' [dev]' : '';
        print('  ❌ ${dep.name}$devTag');
      }
      print('');
      print('💡 建议: 考虑从 pubspec.yaml 中移除这些未使用的依赖');
      print('');
    } else {
      print('✅ 所有依赖都在使用中！');
      print('');
    }

    if (verbose && usedDeps.isNotEmpty) {
      print('✅ 已使用的依赖 (${usedDeps.length}):');
      print('-' * 60);
      for (final dep in usedDeps) {
        final devTag = dep.isDevDep ? ' [dev]' : '';
        print('  ✓ ${dep.name}$devTag (${dep.importCount} 处引用)');
        
        if (dep.foundInFiles.length <= 3) {
          for (final file in dep.foundInFiles) {
            print('    - $file');
          }
        } else {
          for (var i = 0; i < 3; i++) {
            print('    - ${dep.foundInFiles[i]}');
          }
          print('    ... 还有 ${dep.foundInFiles.length - 3} 个文件');
        }
      }
      print('');
    }
  }
}
