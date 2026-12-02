import 'dart:math';
import 'constant.dart';
import './template/index.dart';
import 'template/base_op_common.dart';
import 'utils.dart';

String getPartString(String pureFilename) {
  return '''
      $confuseCodeStartFlag
      part '$pureFilename.confuse.dart'; 
      $confuseCodeEndFlag
  '''
  ;
}
/// 原来文件增加
String getPartOfString(String filename) {
  return '''
      part of '$filename'; 

  '''
  ;
}

// part of 混淆文件的调用入口 返回字符串数组 [混淆文件内容， 调用类调用内容， ]
List<String> getPartOfTemplate(String classname, Map<String, List<String>> classVariables, [String? callMethod]) {
  final extensionClassname = capitalizeFirstLetter(getRandomMethodName());
  final template =
      _getTempate(classname, classVariables);


  // 插入类初始化调用代码
  final vName = getRandomVariableWord();
  // [codeStr, lastVariableName, lastVariableType];
  final codes = generateCodeWithTarget(vName, 'String', 'int', maxStepRand: 2);

  return [
    // xxx.confuse.dart 文件的内容
    '''
      extension $extensionClassname on $classname {
        static const bool _wrapKDebugMode = !bool.fromEnvironment('dart.vm.product') && !bool.fromEnvironment('dart.vm.profile');
        ${template[0]}
      }
      
  ''',
    // 插入原类的内容
  '''
    $confuseCodeStartFlag
    if (${template[3]}()) {
      try {
        String $vName = ${template[1]}();
        ${codes[0]}
        $extensionClassname.${template[2]} = ${codes[1]};
      } catch(e) { 
        // ignore: avoid_print
        print('[confuse in ${callMethod ?? "method"} error]: \$e');
      }
    }
    $confuseCodeEndFlag
  ''',
  ];
}

List<String> coreTypeList = [
  'int',
  'bool',
  'String',
  'List<int>',
  'List<bool>',
  'List<String>'
];
List<String> coreTypeInitValueList = [
  '${rand.nextInt(10000)}',
  (rand.nextBool() ? 'true' : 'false'),
  '\'${getRandomWord()}\'',
  '[]',
  '[]',
  '[]'
];

final rand = Random();

List<String> _getFunctionGroup(String classname) {
  final method = getRandomMethodName(classname);
  final method2 = getRandomMethodName(classname);
  final method3 = getRandomMethodName(classname);
  final word =  getRandomVariableWord(classname);
  final maxCoreTypeIndex = coreTypeList.length - 1;
  final wordIndex = rand.nextInt(maxCoreTypeIndex);
  final wordType = coreTypeList[wordIndex];

  final word2 =  getRandomVariableWord(classname);
  final word2Index = rand.nextInt(maxCoreTypeIndex);
  final word2Type = coreTypeList[word2Index];

  final word3 =  getRandomVariableWord(classname);
  final word3Index = rand.nextInt(maxCoreTypeIndex);
  final word3Type = coreTypeList[word3Index];
  // int
  final total =  getRandomVariableWord(classname);

  final aMethodIndex = rand.nextInt(maxCoreTypeIndex);
  final aMethodReturnType = coreTypeList[aMethodIndex];
  final aMethod = generateCodeWithTarget('param', wordType, aMethodReturnType);

  final bMethodIndex = rand.nextInt(maxCoreTypeIndex);
  final bMethodReturnType = coreTypeList[bMethodIndex];
  final bMethod = generateCodeWithTarget('param', word2Type, bMethodReturnType);

  final caMethod = generateCodeWithTarget('aRet', aMethodReturnType, 'int', maxStepRand: 2);
  final cbMethod = generateCodeWithTarget('bRet', bMethodReturnType, 'int', maxStepRand: 2);
  final ccMethod = generateCodeWithTarget('total', 'int', 'String', maxStepRand: 2);

  String template = '''
  static $wordType $word = ${coreTypeInitValueList[wordIndex]};
  static int $total = 0;
  static $word2Type $word2 = ${coreTypeInitValueList[word2Index]};
  static $word3Type $word3 = ${coreTypeInitValueList[word3Index]};
  
  $aMethodReturnType $method($wordType param) {
    try {
        ${aMethod[0]}
        return ${aMethod[1]};
    } catch(e) { 
    // ignore: avoid_print
    print('[add method]: \$e'); if(_wrapKDebugMode) rethrow;}
    return ${coreTypeInitValueList[aMethodIndex]};
  }
  $bMethodReturnType $method2($word2Type param) {
    try {
      ${bMethod[0]}
      return ${bMethod[1]};
    } catch(e) { 
    // ignore: avoid_print
    print('[add method]: \$e'); if(_wrapKDebugMode) rethrow;}
    return ${coreTypeInitValueList[bMethodIndex]};
  }
  
  String $method3() {
    try {
      $aMethodReturnType aRet = $method($word);
      ${caMethod[0]}
      
      $bMethodReturnType bRet = $method2($word2);
      ${cbMethod[0]}
  
      $total = ${caMethod[1]} + ${cbMethod[1]};
      int total = $total;
      ${ccMethod[0]}
      return ${ccMethod[1]};    
    } catch(e) { 
    // ignore: avoid_print
    print('[add method]: \$e'); if(_wrapKDebugMode) rethrow;}
    return '';
  }
''';

  return [template, method3, 'String', total];
}

// 获取添加类方法的模版
List<String> _getTempate(String originalClassname, Map<String, List<String>> classVariables) {
  String classname = originalClassname.toLowerCase();
  List<String> result = [];
  String template = '';
  int callNum = rand.nextInt(10) + 1;
  for(int i=0; i<callNum; i++) {
    result = _getFunctionGroup(classname);
    template += result[0];
  }

  // 最后一套组合 类变量组合函数处理
  String method3 = result[1];
  String total = result[3];
  String templateWithClassVariables = '';
  String methodHandleClassVariables = method3;

  if (classVariables.isNotEmpty) {
    methodHandleClassVariables = getRandomMethodName(classname);
    String boolHandleStr = 'true';
    String numHandleStr = '100.23 + $total';
    String stringHandleStr = 'List<String> c = [];';

    // 所有bool 行取&&操作
    if (classVariables['bool'] != null) {
      classVariables['bool']?.forEach((element) {
        boolHandleStr += '${_getRandomTrue() ? '&&' : '||'} $element';
      });
    }
    if (classVariables['boolStatic'] != null) {
      classVariables['boolStatic']?.forEach((element) {
        boolHandleStr += '${_getRandomTrue() ? '&&' : '||'} $originalClassname.$element';
      });
    }
    if (classVariables['boolNull'] != null) {
      classVariables['boolNull']?.forEach((element) {
        boolHandleStr += '${_getRandomTrue() ? '&&' : '||'} ($element ?? ${_getRandomTrue() ? 'true' : 'false'})';
      });
    }
    // 所有num类型 取++ 或者 -- 操作
    if (classVariables['num'] != null) {
      classVariables['num']?.forEach((element) {
        numHandleStr += '${_getRandomTrue() ? '+' : '-'} $element';
      });
    }
    if (classVariables['numStatic'] != null) {
      classVariables['numStatic']?.forEach((element) {
        numHandleStr += '${_getRandomTrue() ? '+' : '-'} $originalClassname.$element';
      });
    }


    // 所有string类型进行List操作
    if (classVariables['string'] != null) {
      classVariables['string']?.forEach((element) {
        stringHandleStr += 'c.add($element);';
      });
    }
    if (classVariables['stringStatic'] != null) {
      classVariables['stringStatic']?.forEach((element) {
        stringHandleStr += 'c.add($originalClassname.$element);';
      });
    }



    templateWithClassVariables = '''
        String $methodHandleClassVariables() {
          try {
            $method3();
            // 处理bool类型
            bool a = $boolHandleStr;
            double b = $numHandleStr;
            $stringHandleStr
            return a ? c.join(',') : b.toString();
          } catch(e) { 
          // ignore: avoid_print
          print('[add method]: \$e'); if(_wrapKDebugMode) rethrow;}
          return '';
        }
    ''';
  }

  final method4 = getRandomMethodName(classname);
  final [templateReleaseSureFalseMethod , templateReleaseSureFalse] = createReleaseSureFalseCode(method4);

  return [template + templateWithClassVariables + templateReleaseSureFalse,
    methodHandleClassVariables,
    total,
    templateReleaseSureFalseMethod,
  ];
}


/// 50%概率为真
bool _getRandomTrue() {
  final rand = Random();
  return rand.nextBool();
  // return rand.nextInt(100) < 50;
}