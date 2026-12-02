import 'dart:collection';
import 'dart:io';
import 'package:dart_style/dart_style.dart';
import 'package:yaml_modify/yaml_modify.dart';

const mainFilePath = './lib/main_prod.dart';
final dartFormatter = DartFormatter(fixes: [StyleFix.singleCascadeStatements]);

void main(List<String> args) async {
  final cmd = args[0];
  if (cmd == 'add') {
    await add();
  } else if (cmd == 'clean') {
    await clean();
  } else if (cmd == 'pubAdd') {
    await pubAddFirebasePubspec();
  }
}


Future<void> add() async {
  copyDirectory(Directory('./scripts/template_code/firebase'), Directory('./lib/firebase'));

  // 1. 读取main.dart文件
  File mainFile = File(mainFilePath);
  String fileContent = await mainFile.readAsString();

  // 2. 添加引入文件和调用代码
  final firebaseRegex = RegExp(
      r'// \*\*\* firebase code start.*?firebase code end.*?$',
      multiLine: true,
      dotAll: true);
  Iterable<Match> matches = firebaseRegex.allMatches(fileContent);
  if (matches.isEmpty) return;

  int count = 0;
  int preStart = 0;
  for (Match match in matches) {
    // 使用 group(1) 获取匹配到的内容
    String content = match.group(0)!;
    if (count == 0) {
      fileContent = fileContent.replaceFirst(content, '''
// *** firebase code start ***
import 'firebase/index.dart';
// *** firebase code end ***
      ''', preStart);
    } else if (count == 1) {
      fileContent = fileContent.replaceFirst(content, '''
  // *** firebase code start ***
    await initFireBase();
  // *** firebase code end ***
      ''', preStart);
    }
    preStart = match.start;
    // print('$count $preStart $content');

    count ++;
  }
  // 3. 格式化修改
  fileContent = dartFormatter.format(fileContent);
  // print(fileContent);

  await mainFile.writeAsString(fileContent);
}

Future<void> clean() async {
  Directory('./lib/firebase').deleteSync(recursive: true);

  // 1. 读取main.dart文件
  File mainFile = File(mainFilePath);
  String fileContent = await mainFile.readAsString();

  // 2. 添加引入文件和调用代码
  final firebaseRegex = RegExp(
      r'// \*\*\* firebase code start.*?firebase code end.*?$',
      multiLine: true,
      dotAll: true);
  Iterable<Match> matches = firebaseRegex.allMatches(fileContent);
  if (matches.isEmpty) return;

  int preStart = 0;
  for (Match match in matches) {
    // 使用 group(1) 获取匹配到的内容
    String content = match.group(0)!;
    fileContent = fileContent.replaceFirst(content, '''
// *** firebase code start ***
// *** firebase code end ***
      ''', preStart);
    preStart = match.start;
  }
  // 3. 格式化修改
  fileContent = dartFormatter.format(fileContent);
  // print(fileContent);

  await mainFile.writeAsString(fileContent);
}

const firebaseDevInfo = {
  'firebase_core': {
    'path': 'package/firebase_core/firebase_core'
  },
  'firebase_analytics': {
    'path': 'package/firebase_analytics/firebase_analytics'
  },
};


Future<void> pubAddFirebasePubspec() async {
  File file = File("pubspec.yaml");
  final yaml = loadYaml(file.readAsStringSync());
  final modifiable = getModifiableNode(yaml);
  modifiable.putIfAbsent('flutter', () => HashMap());
  modifiable['dependencies']['firebase_core'] = { 'path': 'package/firebase_core/firebase_core' };
  modifiable['dependencies']['firebase_analytics'] = { 'path': 'package/firebase_analytics/firebase_analytics' };
  final strYaml = toYamlString(modifiable);
  file.writeAsStringSync(strYaml);
}

void copyDirectory(Directory source, Directory destination) async {
  bool isExist = destination.existsSync();
  if (!isExist) {
    destination.createSync(recursive: true);
  }
  source.listSync(recursive: false).forEach((FileSystemEntity entity) {
    if (entity is File) {
      File file = File(entity.path);
      String newPath = '${destination.path}/${file.uri.pathSegments.last}';
      file.copySync(newPath);
    } else if (entity is Directory) {
      String dirname =
      entity.uri.pathSegments.lastWhere((element) => element.isNotEmpty);
      Directory subDirectory = Directory('${destination.path}/$dirname');
      subDirectory.createSync();
      copyDirectory(entity, subDirectory);
    }
  });
}
