import 'dart:math';
import 'dart:convert';
import 'dart:io';
import './random_word.dart';

const confuseCodeStartFlag = '''// *** auto gen by confuse, start ***''';
const confuseCodeEndFlag = '''// *** auto gen by confuse, end ***''';

const methodsToAddCallCustom = [
  '_onConfuseInsert',
  '_onInsertConfuse',
  '_onConfuseMake',
  '_onMakeConfuse',
  '_doShuffleActions',
  '_shuffleDoActions',
  '_makeShuffleActions',
  '_shuffleMakeActions',
  '_buildFuzzyCode',
  '_fuzzyCodeBuilder',
];

const methodsToAddCallDefault = [
  'init',
  'onInit',
  'initData',
];

String getRandomWord() {
  final rand = Random();
  return randomWordArray[rand.nextInt(randomWordArray.length - 1)];
}

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1);
}

String generateRandomString(int length) {
  final random = Random();
  const String charset = "abcdefghijklmnopqrstuvwxyz";
  String randomString = "";

  for (int i = 0; i < length; i++) {
    final randomIndex = random.nextInt(charset.length);
    randomString += charset[randomIndex];
  }
  return randomString;
}

int _count = 0;
String getRandomVariableWord([String? prefix]) {
  final rand = Random();
  final name =
      '${getRandomWord()}${capitalizeFirstLetter(generateRandomString(rand.nextInt(3)))}${_count}';
  _count++;
  if (prefix != null) {
    return '$prefix${capitalizeFirstLetter(name)}';
  }
  return name;
}

String getRandomMethodName([String? prefix]) {
  String name = '${getRandomWord()}${capitalizeFirstLetter(getRandomWord())}';
  final rand = Random();
  if (rand.nextInt(9) < 4) {
    // 40% 概率返回3单词组合
    // 20% 概率数字连接  2
    if (rand.nextInt(9) < 2) {
      name += '2';
    }
    name += capitalizeFirstLetter(getRandomWord());
    // 5% 增加版本
    if (rand.nextInt(100) < 5) {
      name += 'V2';
    }
  }
  if (prefix != null) {
    return '$prefix${capitalizeFirstLetter(name)}';
  }
  return name;
}
