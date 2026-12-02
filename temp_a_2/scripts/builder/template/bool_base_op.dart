import '../constant.dart';
import './base_op_common.dart';

List<CoreTypeOp> _retIntMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'int', selfGenerateCode: (String? variableNumber, [String? variableType]) {

    return ['$variableNumber ? ${rand.nextBool() ? '-' : ''}${getRandomNum(max: 100)} : ${getRandomNum(max: 100)};\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> _retBoolMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'bool', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber ${rand.nextBool() ? '&&' : '||'} ${rand.nextBool() ? 'true' : 'false'};\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'bool', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['!$variableNumber;\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> _retStringMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'toString', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'String', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber ? \'${getRandomWord()} \' : \' ${getRandomWord()} \';\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> _retListMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<bool>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    final tmp = getRandomVariableWord();
    return ['$tmp;\n', getRandomVariableWord(), '''
        List<bool> $tmp = [];
        $tmp.add(\' ${getRandomWord()} \'.length > 10);
        $tmp.add($variableNumber);
    '''];
  }),

  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<bool>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    final tmp = getRandomVariableWord();
    return ['List<bool>.generate($tmp % 5, (index) => (index % ${rand.nextInt(3)+1} == 0), growable: true );;\n', getRandomVariableWord(), '''
       int $tmp = $variableNumber ? ${rand.nextBool() ? '-' : ''}${getRandomNum(max: 100)} : ${getRandomNum(max: 100)};
    '''];
  }),

  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<bool>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    final tmp = getRandomVariableWord();
    return ['$tmp;\n', getRandomVariableWord(), '''
        List<bool> $tmp = [];
        $tmp.addAll([$variableNumber, false, true]);
    '''];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<bool>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    final tmp = getRandomVariableWord();
    return ['$tmp;\n', getRandomVariableWord(), '''
        List<bool> $tmp = [$variableNumber, true, true];
    '''];
  }),
];


Map<String, List<CoreTypeOp>> boolMethods = {
  'bool': _retBoolMethods,
  'int': _retIntMethods,
  'List': _retListMethods,
  'String': _retStringMethods,
};