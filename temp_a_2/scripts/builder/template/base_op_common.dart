import 'dart:math';
import '../constant.dart';

final rand = Random();
enum OpType {
  variableType,
  methodType,
}

String getRandomOneString() {
  const String charset = "abcdefghijklmnopqrstuvwxyz";
  final randomIndex = rand.nextInt(charset.length-1);
  String str = charset[randomIndex];
  return rand.nextBool() ? str.toUpperCase() : str;
}

int getRandomNum({int? min, int? max}) {
  final _max = max ?? 100;
  final _min = min ?? 1;
  return rand.nextInt(_max);
}

// 调用参数
class CallParameter {
  // 参数类型 int | String |  double | bool
  final String type;
  // 参数名称 空字符为随机变量
  String? name;
  String? randomType;
  CallParameter({required this.type, this.name});

  String toString() {
    if (name != null) {
      return '$name,';
    }

    String ret = '';
    if (type == 'int') {
      ret = '${getRandomNum()},';
    } else if (type == 'double') {
      ret = '${rand.nextDouble()},';
    } else if (type == 'bool') {
      ret = '${rand.nextBool()},';
    } else if (type == 'String') {
      if (randomType == null) {
        ret = '\'${getRandomOneString()}\',';
      } else if (randomType == 'getRandomWord') {
        ret = '\'${getRandomWord()}\',';
      }
    }
    return ret;
  }
}


typedef RetStringCallback = List<String> Function(String? variable, [String? variableType]);
// 字符串操作
class CoreTypeOp {
  final OpType type;
  final String name;
  final List<CallParameter> parameters;
  final String retType;
  final String? retTypeDetail;
  // 自定义代码
  final RetStringCallback? selfGenerateCode;
  CoreTypeOp({required this.type, required this.name, required this.parameters, required this.retType, this.selfGenerateCode, this.retTypeDetail});

  List<String> generateCode(String? variable, [String? variableType]) {
    if (selfGenerateCode != null) {
      return selfGenerateCode!(variable, variableType);
    }
    // 根据StringOp结构体生产代码
    String codeStr = name;
    if (type == OpType.methodType) {
      // 函数类型的操作
      if (parameters.isEmpty) {
        // 参数为空
        codeStr += '()';
      } else {
        // 有参数  传入参数
        String allParametersStr = parameters.map((e) => e.toString()).toList().join(' ');
        codeStr += '($allParametersStr)';
      }
    }
    return [codeStr];
  }

}