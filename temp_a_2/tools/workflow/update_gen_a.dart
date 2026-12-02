import 'dart:io';
import 'package:path/path.dart' as path;

void main() async {
  final rootAssetsDir = Directory('assets');
  if (!await rootAssetsDir.exists()) {
    print('Error: assets directory not found');
    return;
  }

  // Find the project specific asset directory (ignoring 2.0x, 3.0x, hidden files)
  // Find all project specific asset directories (ignoring 2.0x, 3.0x, hidden files)
  List<Directory> assetDirs = [];
  try {
    final entities = rootAssetsDir.listSync();
    for (final entity in entities) {
      if (entity is Directory) {
        final name = path.basename(entity.path);
        if (name != '2.0x' && name != '3.0x' && !name.startsWith('.')) {
          assetDirs.add(entity);
        }
      }
    }
  } catch (e) {
    print('Error listing assets directory: $e');
    return;
  }

  if (assetDirs.isEmpty) {
    print('Error: Could not find any project specific assets directory in assets/');
    return;
  }

  print('Found assets directories: ${assetDirs.map((d) => path.basename(d.path)).join(', ')}');

  final buffer = StringBuffer();
  buffer.writeln('class A {');
  buffer.writeln(' // auto gen ,do not edit! ');

  // Sort directories to ensure deterministic output
  assetDirs.sort((a, b) => a.path.compareTo(b.path));

  for (final assetsDir in assetDirs) {
    final dirName = path.basename(assetsDir.path);
    
    final files = assetsDir.listSync(recursive: false)
        .whereType<File>()
        .where((file) => !path.basename(file.path).startsWith('.')) // Ignore hidden files like .DS_Store
        .toList();

    // Sort files to ensure deterministic output
    files.sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final filePath = file.path;
      final fileName = path.basenameWithoutExtension(filePath);
      // Variable name: assets_<dirname>_<filename>
      // Ensure valid dart variable name (replace invalid chars with _)
      final safeDirName = dirName.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final varName = 'assets_${safeDirName}_$safeFileName';
      
      buffer.writeln('     static final String $varName="$filePath";');
    }
  }

  buffer.writeln('}');

  final outFile = File('lib/gen_a/A.dart');
  if (!await outFile.parent.exists()) {
    await outFile.parent.create(recursive: true);
  }
  
  await outFile.writeAsString(buffer.toString());
  print('✅ 成功更新A.dart文件');
}
