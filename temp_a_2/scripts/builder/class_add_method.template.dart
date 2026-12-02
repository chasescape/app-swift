import 'dart:math';
import 'constant.dart';
import 'utils.dart';

final rand = Random();
// 获取添加类方法的模版
String getClassAddMethodTemplate(String originClassname) {
  String lClassname = originClassname.toLowerCase();
  String classname = lClassname.substring(0, lClassname.length > 6 ? 6 : lClassname.length);
  final method = '_cPrefix_${getRandomMethodName(classname)}_cSuffix' ;
  final method2 = getRandomMethodName(classname);
  final word =  getRandomVariableWord(classname);
  final word2 =  getRandomVariableWord(classname);
  final word3 =  getRandomVariableWord(classname);
  final isTrue =  getRandomVariableWord(classname);

  final method3 = '_cpRF_${getRandomWord()}_csRF';
  final [Null , templateReleaseSureFalse] = createReleaseSureFalseCode(method3);

  String template = '''
  $confuseCodeStartFlag
  List<int> $word = [];
  bool $isTrue = ${rand.nextBool() ? 'true' : 'false'};
  String $word2 = '';
  String get $word3 => $word2.trim();
  // ignore: non_constant_identifier_names
  List<int> $method() {
    try {
      $word.add(${rand.nextInt(100000)});
      $word2 = ' $method2 ';
      final isEven = ($word2.length % 2 == 0) && $isTrue;
      if (isEven) {
        String tmp = $word2 + $word3;
         for (int i=0; i<tmp.length; i++) {
          $word.add(i*tmp.length);
        }
      }
      
    } catch(e) { 
    // ignore: avoid_print
    print('[class add error]: \$e');}
    return $word;
  }
  
  $templateReleaseSureFalse
  $confuseCodeEndFlag
''';

  return template;
}

