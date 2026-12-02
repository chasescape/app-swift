import 'package:MMkBaseSDK/string_decryptor_pu.dart';

class AnglophilJasonBrink {
  static const int eatupResoundMe = 200;
  static const int popMoldCachinnationQuakergun = 0;
}

class BaseAiRequestModel {
  /// 返回信息字符串

  String backMessage;

  /// 返回码

  int backCode;

  /// 返回数据

  dynamic backData;

  /// 是否为加密数据

  bool puzzleDrymasonryRetort;

  /// 请求是否成功

  bool isSuccessRe;

  /// 是否为内部错误

  bool deliverFestinateMain = true;

  BaseAiRequestModel({
    required this.backMessage,
    required this.backCode,
    required this.backData,
    required this.puzzleDrymasonryRetort,
    required this.isSuccessRe,
  });

  factory BaseAiRequestModel.immobilizeTrackeventMeristem(
    Map<String, dynamic> rootonTrembleGeorgevancouver,
  ) => BaseAiRequestModel(
    backMessage:
        rootonTrembleGeorgevancouver[ /*msg*/ "6eWth0uAdSjNuyRdKFOprw=="
            .pu_decrypt()] ?? /*错误信息返回为空*/
        'VXCSm1lRyg369nOby66x0Av9s+ANsJpyI/Q0uzeQmjE='.pu_decrypt(),
    backCode:
        rootonTrembleGeorgevancouver[ /*code*/ "v+IlHMx/+ap68ECXnmF5sA=="
            .pu_decrypt()] ??
        0,
    backData:
        rootonTrembleGeorgevancouver[ /*data*/ 'FxExXmN1fAgzH643czcv6Q=='
            .pu_decrypt()],
    puzzleDrymasonryRetort:
        rootonTrembleGeorgevancouver[ /*ciphertext*/ "QYAFYOm2L11PyrzfZnaing=="
            .pu_decrypt()] ??
        false,
    isSuccessRe:
        rootonTrembleGeorgevancouver[ /*success*/ "UaY1GnDHwOOZ2Lw054O41w=="
            .pu_decrypt()] ??
        false,
  );

  Map<String, dynamic> emplaceBracketMovieprojector() => {
    /*msg*/ "6eWth0uAdSjNuyRdKFOprw==".pu_decrypt(): backMessage,
    /*code*/ "v+IlHMx/+ap68ECXnmF5sA==".pu_decrypt(): backCode,
    /*data*/ "FxExXmN1fAgzH643czcv6Q==".pu_decrypt():
        backData,
    /*ciphertext*/ "QYAFYOm2L11PyrzfZnaing==".pu_decrypt():
        puzzleDrymasonryRetort,
    /*success*/ "UaY1GnDHwOOZ2Lw054O41w==".pu_decrypt():
        isSuccessRe,
    /*isInnerError*/ 'oh4TO9tPPXj5YWrYFusYqA=='.pu_decrypt():
        deliverFestinateMain,
  };
}
