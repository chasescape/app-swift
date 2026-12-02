import 'dart:io';

import 'ios_util.dart';

/// 命令行工具
void main(List<String> arguments) {
  IosAddDir.addDir('ios/Runner/MsgUniformlyStencilled');
  // IosAddDir.addFileToExistDir('ios/Runner/AudioModePlugin_2.swift');
}


// 文件条目类
class FileEntry {
  final File file;
  final String buildFileId;
  final String fileRefId;
  final String dirPath;

  FileEntry({
    required this.file,
    required this.buildFileId,
    required this.fileRefId,
    required this.dirPath,
  });
}

// xcode工程添加目录
class IosAddDir {
  // 修复路径 - 应该使用实际的Runner.xcodeproj路径
  static const xcodeProjPath = 'ios/Runner.xcodeproj/project.pbxproj';

  // 往xcode工程 添加文件 （目录已经在xcode中存在）
  static void addFileToExistDir(String filePath) {
    final file = File(filePath);
    if (!file.existsSync()) {
      print('错误：找不到文件: $filePath');
      return;
    }

    final pFile = File(xcodeProjPath);
    String pContent = pFile.readAsStringSync();

    // 获取文件所在目录名
    final filePartList = file.path.split('/');
    final fileName = filePartList.removeLast();
    final dirName = filePartList.last;
    final dirPath = filePartList.join('/');
    // 查找目录是否存在xcode中
    if (!_isDirectoryInXcode(pContent, dirName)) {
      print('错误: 目录$dirName 没有在xcode功能里，$dirPath');
      return;
    }


    // 生成唯一ID和构建所需的条目
    final entries = <FileEntry>[
      FileEntry(
        file: file,
        buildFileId: IosUtil.getUuid2(),
        fileRefId: IosUtil.getUuid2(),
        dirPath: dirPath,
      )
    ];


    // 添加PBXBuildFile条目
    pContent = _addBuildFileEntries(pContent, entries);

    // 添加PBXFileReference条目
    pContent = _addFileReferenceEntries(pContent, entries);
    // 添加文件到已有的group
    pContent = _addFileToGroup(pContent, dirName, entries);

    // 添加到PBXSourcesBuildPhase
    pContent = _addSourcesBuildPhase(pContent, entries);

    // 保存修改后的文件
    pFile.writeAsStringSync(pContent);
    print('成功添加$filePath到Xcode');
  }

  static String _addFileToGroup(String content, String dirName, List<FileEntry> entries) {
    final startIndex = content.indexOf('/* Begin PBXGroup section */');
    if (startIndex == -1) return content;
    final endIndex = content.indexOf('/* End PBXGroup section */');
    if (endIndex == -1) return content;

    int tmpIndex = content.indexOf('/* $dirName */ = {', startIndex);
    if (tmpIndex == -1 || tmpIndex > endIndex) return content;

    tmpIndex = content.indexOf('children = (', tmpIndex);
    if (tmpIndex == -1 || tmpIndex > endIndex) return content;

    // children = ();
    tmpIndex = content.indexOf(');', tmpIndex);
    if (tmpIndex == -1 || tmpIndex > endIndex) return content;

    final groupEntry = StringBuffer();
    for (final entry in entries) {
      final fileName = entry.file.path.split('/').last;
      groupEntry.writeln('\t\t\t\t${entry.fileRefId} /* $fileName */,');
    }


    return _insertStr(content, tmpIndex, groupEntry.toString());
  }

    // 目录是否已经存在xcode工程
  static bool _isDirectoryInXcode(String content, String dirName) {
    final startIndex = content.indexOf('/* Begin PBXGroup section */');
    if (startIndex == -1) return false;
    final endIndex = content.indexOf('/* End PBXGroup section */');
    if (endIndex == -1) return false;

    final resultIndex = content.indexOf('/* $dirName */ = {', startIndex);

    // 找到目录在PBXGroup配置里
    return resultIndex != -1 && resultIndex < endIndex;
  }


  // 往xcode工程 添加目录
  static void addDir(String dirPath) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }


    final pFile = File(xcodeProjPath);
    if (!pFile.existsSync()) {
      print('错误：找不到project.pbxproj文件: $xcodeProjPath');
      return;
    }
    
    String content = pFile.readAsStringSync();
    
    // 获取目录名
    final dirName = dirPath.split('/').last;
    
    // 扫描目录中的所有文件
    final files = _scanDirectory(dir);
    if (files.isEmpty) {
      print('目录 $dirPath 中没有找到文件');
      return;
    }
    
    // 生成唯一ID和构建所需的条目
    final entries = <FileEntry>[];
    for (final file in files) {
      final entry = FileEntry(
        file: file,
        buildFileId: IosUtil.getUuid2(),
        fileRefId: IosUtil.getUuid2(),
        dirPath: dirPath,
      );
      entries.add(entry);
    }
    
    final groupId = IosUtil.getUuid2();
    
    // /* Begin PBXBuildFile section */
    // 添加dirPath里面的文件
    content = _addBuildFileEntries(content, entries);

    // /* Begin PBXFileReference section */
    // 添加dirPath里面的文件
    content = _addFileReferenceEntries(content, entries);

    // /* Begin PBXGroup section */
    // 添加目录信息 （目录名，目录路径，目录类型）
    content = _addGroupEntry(content, dirName, dirPath, groupId, entries);
    content = _addGroupToRunner(content, dirName, groupId);

    // /* Begin PBXSourcesBuildPhase section */
    // 添加dirPath的m文件， 在files = 的 /* AppDelegate.swift in Sources */ 项之后
    content = _addSourcesBuildPhase(content, entries);
    
    // 保存修改后的文件
    pFile.writeAsStringSync(content);
    print('成功添加目录 $dirPath 到Xcode项目');
  }
  
  // 扫描目录中的所有文件
  static List<File> _scanDirectory(Directory dir) {
    final files = <File>[];
    try {
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is File) {
          final extension = entity.path.split('.').last.toLowerCase();
          if (extension == 'h' || extension == 'm' || extension == 'swift') {
            files.add(entity);
          }
        }
      }
    } catch (e) {
      print('扫描目录时出错: $e');
    }
    return files;
  }
  

  
  // 添加PBXBuildFile条目
  static String _addBuildFileEntries(String content, List<FileEntry> entries) {
    final buildFileSection = '/* Begin PBXBuildFile section */';
    final insertIndex = content.indexOf(buildFileSection);
    if (insertIndex == -1) return content;
    
    final insertPoint = content.indexOf('\n', insertIndex) + 1;
    final buildFileEntries = StringBuffer();
    
    for (final entry in entries) {
      if (entry.file.path.endsWith('.m') || entry.file.path.endsWith('.swift')) {
        final fileName = entry.file.path.split('/').last;
        buildFileEntries.writeln('\t\t${entry.buildFileId} /* $fileName in Sources */ = {isa = PBXBuildFile; fileRef = ${entry.fileRefId} /* $fileName */; };');
      }
    }

    return _insertStr(content, insertPoint, buildFileEntries.toString());
  }
  
  // 添加PBXFileReference条目
  static String _addFileReferenceEntries(String content, List<FileEntry> entries) {
    final fileRefSection = '/* Begin PBXFileReference section */';
    final startIndex = content.indexOf(fileRefSection);
    if (startIndex == -1) return content;
    
    final insertPoint = content.indexOf('\n', startIndex) + 1;
    final fileRefEntries = StringBuffer();
    
    for (final entry in entries) {
      final fileName = entry.file.path.split('/').last;
      final fileType = _getFileType(fileName);
      fileRefEntries.writeln('\t\t${entry.fileRefId} /* $fileName */ = {isa = PBXFileReference; lastKnownFileType = $fileType; path = $fileName; sourceTree = "<group>"; };');
    }

    return _insertStr(content, insertPoint, fileRefEntries.toString());
  }
  
  // 添加PBXGroup条目
  static String _addGroupEntry(String content, String dirName, String dirPath, String groupId, List<FileEntry> entries) {
    final groupSection = '/* Begin PBXGroup section */';
    final insertIndex = content.indexOf(groupSection);
    if (insertIndex == -1) return content;
    
    final insertPoint = content.indexOf('\n', insertIndex) + 1;
    final groupEntry = StringBuffer();
    
    groupEntry.writeln('\t\t$groupId /* $dirName */ = {');
    groupEntry.writeln('\t\t\tisa = PBXGroup;');
    groupEntry.writeln('\t\t\tchildren = (');

    for (final entry in entries) {
      final fileName = entry.file.path.split('/').last;
      groupEntry.writeln('\t\t\t\t${entry.fileRefId} /* $fileName */,');
    }
    
    groupEntry.writeln('\t\t\t);');
    groupEntry.writeln('\t\t\tpath = $dirName;');
    groupEntry.writeln('\t\t\tsourceTree = "<group>";');
    groupEntry.writeln('\t\t};');
    
    return content.substring(0, insertPoint) + 
           groupEntry.toString() + 
           content.substring(insertPoint);
  }
  
  // 将新组添加到Runner组中
  static String _addGroupToRunner(String content, String dirName, String groupId) {
    // group配置模块开始
    final sectionStartIndex = content.indexOf('/* Begin PBXGroup section */');
    if (sectionStartIndex == -1) return content;

    final groupStartContent = content.substring(sectionStartIndex);

    final runnerGroupPattern = RegExp(r'/\* Runner \*/ = \{[^}]*children = \([^)]*\);');
    final match = runnerGroupPattern.firstMatch(groupStartContent);
    if (match == null) return content;

    final groupText = match.group(0)!;


    // 在children数组末尾添加项 children = ();
    final childrenEndIndex = groupText.lastIndexOf(');');

    // 全局插入的位置
    final childrenEndIndexInGlobal =  sectionStartIndex + match.start + childrenEndIndex;

    return _insertStr(content, childrenEndIndexInGlobal, '\t\t\t\t$groupId /* $dirName */,\n');
  }


  static String _insertStr(String content, int insertIndex, String newPart) {
    return '${content.substring(0, insertIndex)}$newPart${content.substring(insertIndex)}';
  }
  
  // 添加到PBXSourcesBuildPhase
  static String _addSourcesBuildPhase(String content, List<FileEntry> entries) {
    // /* Begin PBXSourcesBuildPhase section */
    // group配置模块开始
    final sectionStartIndex = content.indexOf('/* Begin PBXSourcesBuildPhase section */');
    if (sectionStartIndex == -1) return content;
    final sectionEndIndex = content.indexOf('/* End PBXSourcesBuildPhase section */');
    if (sectionEndIndex == -1) return content;

    // 寻找第一条 标记性的内容
    final targetSourcesIndex = content.indexOf('/* AppDelegate.swift in Sources */', sectionStartIndex);
    if (targetSourcesIndex == -1 || targetSourcesIndex > sectionEndIndex) return content;

    // 数组的末尾
    final insertPoint = content.indexOf(');', targetSourcesIndex);

    final sourceEntries = StringBuffer();
    
    for (final entry in entries) {
      if (entry.file.path.endsWith('.m') || entry.file.path.endsWith('.swift')) {
        final fileName = entry.file.path.split('/').last;
        sourceEntries.writeln('\t\t\t\t${entry.buildFileId} /* $fileName in Sources */,');
      }
    }

    return _insertStr(content, insertPoint, sourceEntries.toString());
  }
  
  // 获取文件类型
  static String _getFileType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'h':
        return 'sourcecode.c.h';
      case 'm':
        return 'sourcecode.c.objc';
      case 'swift':
        return 'sourcecode.swift';
      default:
        return 'text';
    }
  }
}

