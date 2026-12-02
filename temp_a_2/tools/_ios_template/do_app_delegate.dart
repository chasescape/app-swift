import 'dart:io';

File _getFile() {
  return File('ios/Runner/AppDelegate.swift');
}

// AppDelegate.swift 添加方法 methodCode
void addMethodToAppDelegate(String methodCode) {
  final f = _getFile();
  String content = f.readAsStringSync();
  
  // 在最后一个}前插入 methodT
  final index = content.lastIndexOf('}');
  content = '${content.substring(0, index)}$methodCode${content.substring(index)}';
  f.writeAsStringSync(content);
}

// AppDelegate.swift application 添加调用代码 callCode
void addCallCodeToAppDelegate(String callCode) {
  final f = _getFile();
  String content = f.readAsStringSync();

  // 找到sign的前一行位置
  final signIndex = content.indexOf('super.application(application');
  // signIndex反向寻找第一个\n的位置
  final index = content.lastIndexOf('\n', signIndex);

  content = '${content.substring(0, index)}$callCode${content.substring(index)}';
  f.writeAsStringSync(content);
}

void addCallCodeToApplicationDidBecomeActive(String callCode) {
  // 找到sign, 在末尾添加一行新的
  final sign = 'super.applicationDidBecomeActive(application)';
  final fCode = '\n        $callCode\n';
  _addCodeAfterSign(sign, fCode);
}

/// 添加变量
void addVarToAppDelegate(String code) {
  final sign = '@objc class AppDelegate: FlutterAppDelegate {';
  final fCode = '\n    $code\n';
  _addCodeAfterSign(sign, fCode);
}

// 在标记后面 添加代码
void _addCodeAfterSign(String sign, String code) {
  final f = _getFile();
  String content = f.readAsStringSync();

  final signIndex = content.indexOf(sign);
  final index = signIndex + sign.length;

  content = '${content.substring(0, index)}$code${content.substring(index)}';
  f.writeAsStringSync(content);
}

// AppDelegate.swift 添加引用代码 importCode
void addImportCodeToAppDelegate(String importCode) {
  final f = _getFile();
  String content = f.readAsStringSync();

  // 寻找 AppDelegate:
  int index = content.indexOf('AppDelegate:');
  // 反向寻找第一个import
  index = content.lastIndexOf('import ', index);

  // 插入
  content = '${content.substring(0, index)}$importCode\n${content.substring(index)}';
  f.writeAsStringSync(content);
}

bool isCodeExistAppDelegate(String code) {
  final f = _getFile();
  String content = f.readAsStringSync();
  int index = content.indexOf(code);

  return index != -1;
}