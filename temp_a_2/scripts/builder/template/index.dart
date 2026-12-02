import '../constant.dart';
import './bool_base_op.dart';
import './int_base_op.dart';
import './string_base_op.dart';
import './list_base_op.dart';
import './base_op_common.dart';

String codeStr = '';

List<String> _generateCore(String variableName, String variableType, [String? targetType]) {
  String lastVariableName = variableName;
  String lastVariableType = variableType;

  // 当前变量什么类型 选择什么类型函数
  Map<String, List<CoreTypeOp>> typeMethods = {};
  if (lastVariableType == 'bool') {
    typeMethods = boolMethods;
  } else if (lastVariableType == 'int') {
    typeMethods = intMethods;
  } else if (lastVariableType == 'String') {
    typeMethods = stringMethods;
  } else if (lastVariableType.contains('List')) {
    typeMethods = listMethods;
  }

  String someType = '';
  if (targetType == null) {
    List<String> allTypes = typeMethods.keys.toList();
    someType = allTypes[rand.nextInt(allTypes.length-1)];
  } else {
    someType = targetType;
  }

  List<CoreTypeOp> opList = typeMethods[someType]!;

  // 随机一个string 类型的函数
  int opIndex = opList.length > 1 ? rand.nextInt(opList.length-1) : 0;
  final op = opList[opIndex];
  if (op.selfGenerateCode != null) {
    // 根据StringOp结构体生产代码
    final obj = op.generateCode(lastVariableName, lastVariableType);
    // before code
    if (obj.length > 2) {
      codeStr += obj[2];
    }
    codeStr += '${op.retTypeDetail ?? op.retType} ${obj[1]} = ${obj[0]}';
    // after code
    if (obj.length > 3) {
      codeStr += obj[3];
    }

    lastVariableName = obj[1];
    lastVariableType = op.retTypeDetail ?? op.retType;
  } else {
    final obj = op.generateCode(null);
    // 创建新变量
    String newVariableName = getRandomVariableWord();
    codeStr += '${op.retTypeDetail ?? op.retType} $newVariableName = $lastVariableName.${obj[0]};\n';

    lastVariableName = newVariableName;
    lastVariableType = op.retTypeDetail ?? op.retType;
  }

  return [lastVariableName, lastVariableType];
}

String initCodeStr() => codeStr = '';


// 生成一个字符串操作，传入String 变量名和需要返回类型  产生对应的代码
String generateCodeByRandStep(String variableName, String variableType) {
  // 随机生成多个调用语句
  int callNum = rand.nextInt(5) + 2;

  String lastVariableName = variableName;
  String lastVariableType = variableType;

  for(int i=0; i<callNum; i++) {
    final result = _generateCore(lastVariableName, lastVariableType);
    lastVariableName = result[0];
    lastVariableType = result[1];
  }
  return codeStr;
}

// 带最终生成目标的产生代码
List<String> generateCodeWithTarget(String variableName, String variableType, String targetVariableType, {int? maxStepRand, int? minStep}) {
  initCodeStr();
  // 随机生成多个调用语句
  int callNum = rand.nextInt(maxStepRand ?? 3) + (minStep ?? 1);

  String lastVariableName = variableName;
  String lastVariableType = variableType;

  for(int i=0; i<callNum; i++) {
    final result = _generateCore(lastVariableName, lastVariableType);
    lastVariableName = result[0];
    lastVariableType = result[1];
  }
  // print ('lastVariableType = $lastVariableType, targetVariableType = $targetVariableType');
  // 寻找目标类型代码
  if (lastVariableType != targetVariableType) {
    var result;
    if (!targetVariableType.contains('List')) {
      // 非List类型 直接找目标
      result = _generateCore(lastVariableName, lastVariableType, targetVariableType);
    } else {
      String listContainerType = '';
      if (targetVariableType.contains('bool')) {
        if (lastVariableType != 'bool') {
          listContainerType = 'bool';
        }
      } else if (targetVariableType.contains('int')) {
        if (lastVariableType != 'int') {
          listContainerType = 'int';
        }
      } else if (targetVariableType.contains('String')) {
        if (lastVariableType != 'String') {
          listContainerType = 'String';
        }
      } else {
        throw Error();
      }
      if (listContainerType != '') {
        result = _generateCore(lastVariableName, lastVariableType, listContainerType);
        lastVariableName = result[0];
        lastVariableType = result[1];
      }
      result = _generateCore(lastVariableName, lastVariableType, 'List');
    }
    lastVariableName = result[0];
    lastVariableType = result[1];
  }


  return [codeStr, lastVariableName, lastVariableType];
}