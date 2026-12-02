import '../constant.dart';
import './base_op_common.dart';

List<String> _intBitOpStr = ['&', '|', '^'];
List<CoreTypeOp> _retIntMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'abs', parameters: [], retType: 'int'),
  // 取负 -
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['- $variableNumber;\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber ${rand.nextBool() ? '+' : '-'} ${rand.nextInt(2000)};\n', getRandomVariableWord()];
  }),
  // *
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber * ${rand.nextInt(2000)};\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber ~/ ${rand.nextInt(100)+1};\n', getRandomVariableWord()];
  }),
  // /
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['($variableNumber / ${rand.nextInt(100)+1}).toInt();\n', getRandomVariableWord()];
  }),
  // 取余
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber % ${rand.nextInt(30)+10};\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    String opStr = _intBitOpStr[rand.nextInt(_intBitOpStr.length-1)];
    return ['$variableNumber $opStr ${rand.nextInt(20)+1};\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber << ${rand.nextInt(1)+1};\n', getRandomVariableWord()];
  }),
];

List<String> _boolOpStr = ['<', '<=', '>', '>=', '==', '!='];
List<CoreTypeOp> _retBoolMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'bool', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    String opStr = _boolOpStr[rand.nextInt(_boolOpStr.length-1)];
    return ['$variableNumber $opStr ${rand.nextInt(1000)+30};\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> _retStringMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'toString', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    String opStr = _boolOpStr[rand.nextInt(_boolOpStr.length-1)];
    return ['$variableNumber $opStr ${rand.nextInt(1000)+30} ? \'${getRandomWord()} \' : \' ${getRandomWord()} \';\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> _retListMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<int>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['List<int>.generate($variableNumber % 10, (index) => index * ${rand.nextInt(1000)+1}, growable: true);\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<int>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['List<int>.filled($variableNumber % 10, ${rand.nextInt(1000)+1}, growable: true);\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<int>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    String retVariable = getRandomVariableWord();
    int num = rand.nextInt(4)+1;
    String subStr = '$retVariable.add($variableNumber);\n';
    for (int i = 0; i < num; i++) {
      subStr += '$retVariable.add($variableNumber + ${rand.nextInt(10000)});\n';
    }
    return ['List<int>.empty(growable: true);\n $subStr\n', retVariable];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<bool>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    final tmp = getRandomVariableWord();
    return ['$tmp;\n', getRandomVariableWord(), '''
        List<int> $tmp = [$variableNumber, 1, ${getRandomNum(max: 928282)}];
    '''];
  }),
];


Map<String, List<CoreTypeOp>> intMethods = {
  'bool': _retBoolMethods,
  'int': _retIntMethods,
  'List': _retListMethods,
  'String': _retStringMethods,
};