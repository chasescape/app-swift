import '../constant.dart';
import './base_op_common.dart';

List<CoreTypeOp> stringRetIntMethods = [
  CoreTypeOp(type: OpType.variableType, name: 'length', parameters: [], retType: 'int'),
  CoreTypeOp(type: OpType.methodType, name: 'indexOf', parameters: [], retType: 'int', selfGenerateCode: (String? variable, [String? variableType]) {
    if (variableType == null) return [variable!, getRandomVariableWord()];
    var elem;
    if (variableType.contains('int')) {
      elem =  rand.nextInt(1000);
    } else if (variableType.contains('bool')) {
      elem =  rand.nextBool();
    } else if (variableType.contains('double')) {
      elem =  rand.nextDouble();
    } else if (variableType.contains('String')) {
      elem =  '\'${getRandomOneString()}\'';
    }
    return ['$variable.indexOf(${elem.toString()});\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> stringRetBoolMethods = [
  CoreTypeOp(type: OpType.methodType, name: 'contains', parameters: [], retType: 'bool', selfGenerateCode: (String? variable, [String? variableType]) {
    if (variableType == null) return [variable!, getRandomVariableWord()];
    var elem;
    if (variableType.contains('int')) {
      elem =  rand.nextInt(1000);
    } else if (variableType.contains('bool')) {
      elem =  rand.nextBool();
    } else if (variableType.contains('double')) {
      elem =  rand.nextDouble();
    } else if (variableType.contains('String')) {
      elem =  '\'${getRandomOneString()}\'';
    }
    return ['$variable.contains(${elem.toString()});\n', getRandomVariableWord()];
  }),
];

List<CoreTypeOp> stringRetStringMethods = [
  CoreTypeOp(type: OpType.methodType, name: '[]', parameters: [], retType: 'String', selfGenerateCode: (String? variable, [String? variableType]) {
    final retVariable = getRandomVariableWord();
    if (variableType == null) return [variable!, retVariable];
    final num = rand.nextInt(3) + 3;
    String addCode = '';
    var elem;
    for (int i=0; i<num; i++) {
      if (variableType.contains('int')) {
        elem =  rand.nextInt(1000);
      } else if (variableType.contains('bool')) {
        elem =  rand.nextBool();
      } else if (variableType.contains('double')) {
        elem =  rand.nextDouble();
      } else if (variableType.contains('String')) {
        elem =  '\'${getRandomWord()}\'';
      }
      addCode += '\n$variable.add(${elem.toString()});';
    }
    String extraAddCode = '';
    String retStringCode = '';
    if (variableType.contains('int')) {
      String countStr = getRandomVariableWord();
      extraAddCode = ''' 
        int $countStr = 0;
        for (int item in $variable) {
          $countStr += item; 
        }
      ''';
      retStringCode = '$countStr.toString();\n';
    } else if (variableType.contains('bool')) {
      String countStr = getRandomVariableWord();
      String boolOp = rand.nextBool() ? '&&' : '||';
      extraAddCode = ''' 
        int count = 0;
        $variable.forEach((item) {
          if (item) count ++;
        });
        bool $countStr = (count % 2 == 1) $boolOp ${rand.nextBool() ? 'false' : 'true'};
      ''';
      retStringCode = '$countStr.toString();\n';
    } else if (variableType.contains('double')) {
      String countStr = getRandomVariableWord();
      extraAddCode = ''' 
        double $countStr = 0.0;
        for (int i=0; i<$variable.length; i++) {
          final item = $variable[i];
          $countStr += item; 
        }
      ''';
      retStringCode = '$countStr.toString();\n';
    } else if (variableType.contains('String')) {
      final index = rand.nextInt(num-1);
      retStringCode = '$variable[$index];\n';
    }

    return [retStringCode, retVariable, ''' 
      $addCode
      $variable.removeAt(${rand.nextInt(num)});
      $extraAddCode
    '''];
  }),
];


Map<String, List<CoreTypeOp>> listMethods = {
  'int': stringRetIntMethods,
  'bool': stringRetBoolMethods,
  'String': stringRetStringMethods,
};
