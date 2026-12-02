import 'dart:io';
import 'dart:async';

/// 在项目文件中批量替换字符串
///
/// 提供可复用的函数接口，可以被其他脚本调用
Future<void> replaceStringInFiles(String oldString, String newString,
    {List<String>? searchDirs}) async {
  final config = _parseArguments([]);
  final replacer = StringReplacer(
    oldString: oldString,
    newString: newString,
    extensions: config.extensions,
    searchDirs: searchDirs ?? config.searchDirs,
    excludeDirs: config.excludeDirs,
    dryRun: config.dryRun,
    verbose: config.verbose,
  );

  await replacer.execute();
  return;
}

/// 在项目文件中搜索字符串
///
/// 提供可复用的函数接口，返回包含指定字符串的文件列表
Future<List<File>> searchStringInFiles(String searchString,
    {List<String>? searchDirs}) async {
  final config = _parseArguments([]);
  final searcher = StringSearcher(
    searchString: searchString,
    extensions: config.extensions,
    searchDirs: searchDirs ?? config.searchDirs,
    excludeDirs: config.excludeDirs,
  );

  return await searcher.search();
}

/// 项目文件字符串替换脚本
///
/// 使用示例:
/// ```dart
/// dart tools/util/rs.dart "oldString" "newString"
/// ```
///
/// 配置选项:
/// - 可配置文件扩展名
/// - 可配置搜索目录
/// - 并发处理以提高性能
void main(List<String> args) async {
  if (args.length < 2) {
    print('用法: dart rs.dart <原字符串> <替换字符串> [选项]');
    print('');
    print('选项:');
    print('  --extensions=ext1,ext2  指定文件扩展名 (默认: dart)');
    print('  --dirs=dir1,dir2        指定搜索目录，支持相对路径或绝对路径 (默认: lib,package)');
    print('  --exclude=dir1,dir2     排除的目录 (默认: .dart_tool,build,.git)');
    print('  --dry-run               仅显示将要修改的文件,不实际修改');
    print('  --verbose               显示详细信息');
    print('');
    print('示例:');
    print('  dart rs.dart "oldText" "newText"');
    print('  dart rs.dart "oldText" "newText" --extensions=dart,yaml');
    print('  dart rs.dart "oldText" "newText" --dirs=lib,package --dry-run');
    print(
        '  dart rs.dart "oldText" "newText" --dirs=/absolute/path/to/dir --verbose');
    exit(1);
  }

  final oldString = args[0];
  final newString = args[1];

// 解析命令行参数
  final config = _parseArguments(args.skip(2).toList());

  final replacer = StringReplacer(
    oldString: oldString,
    newString: newString,
    extensions: config.extensions,
    searchDirs: config.searchDirs,
    excludeDirs: config.excludeDirs,
    dryRun: config.dryRun,
    verbose: config.verbose,
  );

  await replacer.execute();
}

/// 配置类
class Config {
  final List<String> extensions;
  final List<String> searchDirs;
  final List<String> excludeDirs;
  final bool dryRun;
  final bool verbose;

  Config({
    required this.extensions,
    required this.searchDirs,
    required this.excludeDirs,
    required this.dryRun,
    required this.verbose,
  });
}

/// 解析命令行参数
Config _parseArguments(List<String> args) {
  var extensions = ['dart'];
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
  var dryRun = false;
  var verbose = false;

  for (final arg in args) {
    if (arg.startsWith('--extensions=')) {
      extensions = arg.substring('--extensions='.length).split(',');
    } else if (arg.startsWith('--dirs=')) {
      searchDirs = arg.substring('--dirs='.length).split(',');
    } else if (arg.startsWith('--exclude=')) {
      excludeDirs = arg.substring('--exclude='.length).split(',');
    } else if (arg == '--dry-run') {
      dryRun = true;
    } else if (arg == '--verbose') {
      verbose = true;
    }
  }

  return Config(
    extensions: extensions,
    searchDirs: searchDirs,
    excludeDirs: excludeDirs,
    dryRun: dryRun,
    verbose: verbose,
  );
}

/// 字符串替换器
class StringReplacer {
  final String oldString;
  final String newString;
  final List<String> extensions;
  final List<String> searchDirs;
  final List<String> excludeDirs;
  final bool dryRun;
  final bool verbose;

  StringReplacer({
    required this.oldString,
    required this.newString,
    required this.extensions,
    required this.searchDirs,
    required this.excludeDirs,
    required this.dryRun,
    required this.verbose,
  });

  /// 执行替换
  Future<void> execute() async {
    final startTime = DateTime.now();

    print('🔍 开始搜索...');
    print('原字符串: "$oldString"');
    print('替换字符串: "$newString"');
    print('文件扩展名: ${extensions.join(", ")}');
    print('搜索目录: ${searchDirs.join(", ")}');
    print('排除目录: ${excludeDirs.join(", ")}');
    if (dryRun) {
      print('⚠️  模拟运行模式 (不会实际修改文件)');
    }
    print('');

// 收集所有需要处理的文件
    final files = await _collectFiles();

    if (files.isEmpty) {
      print('❌ 未找到符合条件的文件');
      return;
    }

    print('📁 找到 ${files.length} 个文件');
    print('');

// 并发处理文件以提高性能
    final results = await _processFilesInParallel(files);

// 统计结果
    final modifiedFiles = results.where((r) => r.modified).toList();
    final totalReplacements =
        results.fold<int>(0, (sum, r) => sum + r.replacementCount);

    print('');
    print('✅ 完成!');
    print('处理文件数: ${files.length}');
    print('修改文件数: ${modifiedFiles.length}');
    print('替换次数: $totalReplacements');

    final duration = DateTime.now().difference(startTime);
    print('耗时: ${duration.inMilliseconds}ms');

    if (modifiedFiles.isNotEmpty) {
      print('');
      print('修改的文件:');
      for (final result in modifiedFiles) {
        print('  ${result.filePath} (${result.replacementCount} 处)');
      }
    }
  }

  /// 收集所有需要处理的文件
  Future<List<File>> _collectFiles() async {
    final files = <File>[];
    final projectRoot = Directory.current;

    for (final dirName in searchDirs) {
      // 判断是绝对路径还是相对路径
      // 绝对路径：以 / 开头（Unix/Linux/macOS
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

// 检查文件扩展名
    for (final ext in extensions) {
      if (path.endsWith('.$ext')) {
        return true;
      }
    }

    return false;
  }

  /// 并发处理文件
  Future<List<ProcessResult>> _processFilesInParallel(List<File> files) async {
// 使用并发处理,但限制并发数以避免过多的文件句柄
    const concurrency = 10;
    final results = <ProcessResult>[];

    for (var i = 0; i < files.length; i += concurrency) {
      final batch = files.skip(i).take(concurrency);
      final batchResults = await Future.wait(
        batch.map((file) => _processFile(file)),
      );
      results.addAll(batchResults);
    }

    return results;
  }

  /// 处理单个文件
  Future<ProcessResult> _processFile(File file) async {
    try {
// 读取文件内容
      final content = await file.readAsString();

// 检查是否包含要替换的字符串
      if (!content.contains(oldString)) {
        if (verbose) {
          print('⏭️  跳过 (无匹配): ${file.path}');
        }
        return ProcessResult(
          filePath: file.path,
          modified: false,
          replacementCount: 0,
        );
      }

// 执行替换
      final newContent = content.replaceAll(oldString, newString);
      final replacementCount = oldString.allMatches(content).length;

      if (!dryRun) {
// 写回文件
        await file.writeAsString(newContent);
        if (verbose) {
          print('✏️  已修改: ${file.path} ($replacementCount 处)');
        }
      } else {
        print('🔍 将修改: ${file.path} ($replacementCount 处)');
      }

      return ProcessResult(
        filePath: file.path,
        modified: true,
        replacementCount: replacementCount,
      );
    } catch (e) {
      print('❌ 处理文件失败: ${file.path}');
      print('   错误: $e');
      return ProcessResult(
        filePath: file.path,
        modified: false,
        replacementCount: 0,
        error: e.toString(),
      );
    }
  }
}

/// 处理结果
class ProcessResult {
  final String filePath;
  final bool modified;
  final int replacementCount;
  final String? error;

  ProcessResult({
    required this.filePath,
    required this.modified,
    required this.replacementCount,
    this.error,
  });
}

/// 字符串搜索器
class StringSearcher {
  final String searchString;
  final List<String> extensions;
  final List<String> searchDirs;
  final List<String> excludeDirs;

  StringSearcher({
    required this.searchString,
    required this.extensions,
    required this.searchDirs,
    required this.excludeDirs,
  });

  /// 执行搜索
  Future<List<File>> search() async {
    final files = await _collectFiles();
    final matchedFiles = <File>[];

    for (final file in files) {
      try {
        final content = await file.readAsString();
        if (content.contains(searchString)) {
          matchedFiles.add(file);
        }
      } catch (e) {
        // 忽略读取错误
      }
    }

    return matchedFiles;
  }

  /// 收集所有需要处理的文件
  Future<List<File>> _collectFiles() async {
    final files = <File>[];
    final projectRoot = Directory.current;

    for (final dirName in searchDirs) {
      final isAbsolutePath = dirName.startsWith('/');
      final dir = isAbsolutePath
          ? Directory(dirName)
          : Directory('${projectRoot.path}/$dirName');

      if (!await dir.exists()) {
        continue;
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

    // 检查文件扩展名
    for (final ext in extensions) {
      if (path.endsWith('.$ext')) {
        return true;
      }
    }

    return false;
  }
}
