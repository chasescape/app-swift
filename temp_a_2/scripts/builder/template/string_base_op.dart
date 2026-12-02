import '../constant.dart';
import './base_op_common.dart';

List<CoreTypeOp> stringRetIntMethods = [
  CoreTypeOp(type: OpType.variableType, name: 'length', parameters: [], retType: 'int'),
  CoreTypeOp(type: OpType.methodType, name: 'indexOf', parameters: [CallParameter(type: 'String')], retType: 'int'),
];

List<CoreTypeOp> stringRetBoolMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'contains', parameters: [CallParameter(type: 'String')], retType: 'bool'),
];

List<CoreTypeOp> stringRetStringMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'toUpperCase', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'toLowerCase', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'trim', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'trimLeft', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'trimRight', parameters: [], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'replaceAll', parameters: [CallParameter(type: 'String'), CallParameter(type: 'String')], retType: 'String'),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'String', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    List<String> trimOp = ['trim', 'trimLeft', 'trimRight'];
    return ['$variableNumber.toUpperCase().${trimOp[rand.nextInt(trimOp.length-1)]}();\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'substring', parameters: [], retType: 'String', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber.substring(0, 1);\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'replaceAll', parameters: [], retType: 'String', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return ['$variableNumber.replaceAll(\'${getRandomOneString()}\', \'${getRandomWord()}\');\n', getRandomVariableWord()];
  }),
  CoreTypeOp(type: OpType.methodType, name: 'connectTop', parameters: [], retType: 'String', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return [' \'${getRandomWord()}  \$$variableNumber  ${getRandomWord()} \';\n', getRandomVariableWord()];
  }),

  CoreTypeOp(type: OpType.methodType, name: 'connectTop2', parameters: [], retType: 'String', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    return [' \'${getRandomWord()}\' +  $variableNumber +  \'${getRandomOneString()}\'  ;\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> stringRetListMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'split', parameters: [CallParameter(type: 'String')], retType: 'List', retTypeDetail: 'List<String>'),
  CoreTypeOp(type: OpType.methodType, name: 'customGenerateCode', parameters: [], retType: 'List', retTypeDetail: 'List<bool>', selfGenerateCode: (String? variableNumber, [String? variableType]) {
    final tmp = getRandomVariableWord();
    return ['$tmp;\n', getRandomVariableWord(), '''
        List<String> $tmp = [$variableNumber, \'${getRandomOneString()}\'];
    '''];
  }),
];


Map<String, List<CoreTypeOp>> stringMethods = {
  'int': stringRetIntMethods,
  'bool': stringRetBoolMethods,
  'String': stringRetStringMethods,
  'List': stringRetListMethods,
};

