import 'dart:io';

import 'ios_util.dart';

// 使用说明:
// dart run tools/_argo_size/xcode_id_change.dart


/// 命令行工具
void main(List<String> arguments) {
  Xcode().changeId();
}


class Xcode {
  // 修复路径 - 应该使用实际的Runner.xcodeproj路径
  static const xcodeProjPath = 'ios/Runner.xcodeproj/project.pbxproj';

  /// 替换xcode工程的所有id
  Future<void> changeId() async {
    // 读取工程文件内容
    final pFile = File(xcodeProjPath);
    String content = pFile.readAsStringSync();

    // 收集所有id
    // id的生成规则为24字符串
    final idRegex = RegExp(r'([0-9A-F]{24})');
    final matches = idRegex.allMatches(content);
    final allIdList = matches.map((e) => e.group(1)).toList();
    // print(allIdList);
    // 将allIdList 文件保存, 调试使用
    // File('./tools/_argo_size/allIdList.txt').writeAsStringSync(allIdList.join('\n'));



    // 去重
    final oldSet = allIdList.toSet();
    final uAllIdList = oldSet.toList();


    // 生成对应新的id, 
    Set<String> newIdSet = {};
    String newId = '';
    Map<String, String> oldToNewMap = {};
    for (final id in uAllIdList) {
      newId = IosUtil.getUuid2();
      // 需要确保新id不跟旧的和已经生成的重复
      while (oldSet.contains(newId) || newIdSet.contains(newId)) {
        newId = IosUtil.getUuid2();
      }
      newIdSet.add(newId);
      oldToNewMap['$id'] = newId;
    }
    print('xcode id总数 ${oldToNewMap.length}');


    // 替换所有旧id为新id
    for (final id in oldToNewMap.keys) {
      final nId = oldToNewMap[id]!;
      content = content.replaceAll(id, nId);
    }
    pFile.writeAsStringSync(content);
  }
}