import 'dart:math';

import 'random_word.dart';

final rand = Random();
int getNum(int max) => rand.nextInt(max);

int getRNum() => rand.nextInt(100);

/// 百分比概率为真， 例如  percent 60， 60%概率为真
bool getTure(int percent) => getRNum()+1 < percent;

List<String> getWord2() {
  int num = rand.nextInt(5) + 1;

  List<String> ret = [];
  for(int i = 0; i<num; i++) {
    final wordIndex = rand.nextInt(randomWordArray.length);
    ret.add(randomWordArray[wordIndex]);
  }
  return ret;
}

List<String> getWord3() {
  int num = rand.nextInt(4) + 3;

  List<String> ret = [];
  for(int i = 0; i<num; i++) {
    final wordIndex = rand.nextInt(randomWordArray.length);
    ret.add(randomWordArray[wordIndex]);
  }
  return ret;
}

List<String> getWord([int num = 1]) {
  List<String> ret = [];
  for(int i = 0; i<num; i++) {
    final wordIndex = rand.nextInt(randomWordArray.length);
    ret.add(randomWordArray[wordIndex]);
  }
  return ret;
}


String getSentence(String str) {
  final wArr = getWord3();
  wArr.insert(rand.nextInt(wArr.length), str);
  return wArr.join(' ');
}

String _upperWord(String word) {
  if (word.isEmpty) {
    return word;
  }
  return word[0].toUpperCase() + word.substring(1);
}

String getUpperVar(int num) => getWord(num).map((item) => _upperWord(item)).join();
String getVar(int num) {
  final firstW = getWord(1).first;
  return '$firstW${getWord(num-1).map((item) => _upperWord(item)).join()}';
}

String getVar2(int num, String str) {
  final firstW = getWord(1).first;
  final otherW = getWord(num-1).map((item) => _upperWord(item)).toList();
  if (otherW.length > 1) {
    otherW.insert(rand.nextInt(otherW.length), str);
  } else {
    otherW.add(str);
  }

  final wArr = [firstW, ...otherW];
  return wArr.join();
}

String getUpperVar2(int num, String str) {
  final wArr = getWord(num).map((item) => _upperWord(item)).toList();
  wArr.insert(rand.nextInt(wArr.length), str);
  return wArr.join('');
}


String getPrintWord() => ['print', 'echo', 'man', 'show', 'toInfo'][rand.nextInt(5)];

List<String> gType = ['(nonatomic, assign ) int ', '(nonatomic, copy) NSString *'];

String getType() => gType[rand.nextInt(2)];
