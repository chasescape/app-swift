import 'dart:math';

class IosUtil {
  /// 生成IOS唯一的UUID 24位
  /// 在声网包体积大小优化配置上用， 能用
  static String getUuid() {
    final random = Random();
    // 生成12字节（96位）的随机数据，对应24位十六进制字符
    final bytes = List<int>.generate(12, (i) => random.nextInt(256));

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join('');
    return hex.toUpperCase();
  }

  // 生成唯一ID
  // 在添加文件和添加目录脚本上使用，感觉更加靠近xcode 的 id
  static String getUuid2() {
    final random = Random();
    final chars = 'ABCDEF0123456789';
    return List.generate(24, (index) => chars[random.nextInt(chars.length)]).join();
  }

  // 在build phase配置添加新脚本
  // /* End PBXShellScriptBuildPhase section */
  static String addItemInBuildPhase(String pbxprojContent, String newItemContent, String uuid, String comment) {
    // 添加配置内容
    // 找到/* End PBXShellScriptBuildPhase section */之前插入
    final endSection = '/* End PBXShellScriptBuildPhase section */';
    int index = pbxprojContent.indexOf(endSection);
    if (index == -1) {
      throw Exception('无法找到$endSection');
    }

    final newContent = '${pbxprojContent.substring(0, index)}$newItemContent\n${pbxprojContent.substring(index)}';


    // 添加buildPhases数组 （配置显示）
    // 找到/* Begin PBXNativeTarget section */ 在这之后 寻找 /* Runner */ = {
    final titleStartSection = '/* Begin PBXNativeTarget section */';
    index = newContent.indexOf(titleStartSection);
    if (index == -1) {
      throw Exception('无法找到$titleStartSection');
    }
    final beforeBeginContent = newContent.substring(0, index);


    final runnerRegex = RegExp(
      r'(/\* Runner \*/ = \{[\s\S]*?buildPhases = \(\s*)([\s\S]*?)(\s*\);)',
      multiLine: true,
    );
    String beginContent = newContent.substring(index);
    final match = runnerRegex.firstMatch(beginContent);
    if (match == null) {
      throw Exception('无法找到Runner target的buildPhases配置');
    }
    final prefix = match.group(1)!;
    final buildPhases = match.group(2)!;
    final suffix = match.group(3)!;

    // 检查是否已经存在
    if (buildPhases.contains(uuid)) {
      return newContent;
    }
    // 在最后一个构建步骤之后添加
    final buildPhasesWithNewItem = '$buildPhases\n\t\t\t\t$uuid $comment,';
    beginContent = beginContent.replaceFirst(runnerRegex, '$prefix$buildPhasesWithNewItem$suffix');

    return '$beforeBeginContent$beginContent';
  }



  static String createItemInBuildPhase(String uuid, String comment, String configItem) {
    return '		$uuid $comment = $configItem';
  }
}
