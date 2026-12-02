enum CodeType {
  classType,
  methodType
}

// 代码片段
class CodeFragment {
  CodeType type;
  String name;
  int start;
  int end;
  String? content;
  CodeFragment(
      {required this.type,
      required this.name,
      required this.start,
      required this.end});
}

class ClassCode {
  CodeFragment code;
  List<CodeFragment> methods = [];

  ClassCode({
    required CodeType type,
    required String name,
    required int start,
    required int end,
  }) : code = CodeFragment(
    type: type, name: name, start: start, end: end,
  );

  String get name => code.name;
  int get start => code.start;
  int get end => code.end;

  void addMethod(CodeFragment method) {
    methods.add(method);
  }
}

