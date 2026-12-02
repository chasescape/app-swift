import 'package:MMkBaseSDK/string_decryptor_pu.dart';


//下单模型
class rumpleSideviewTitanosauridae {

  /// 订单金额 【orderAmount】
  final int prescribeRateArrowwormLivingroomset;
  /// 订单ID 【orderId】  
  final String unbraidInsistenceGiantredpaintbrush;
  /// 签名 【signs】
  final String beatSessionsRidgeling;
  /// 用户ID 【userId】
  final int decryptClearcutNonprofit;
  /// 唯一标识 【uuidString】
  final String stifleMaintainGowencypressSensitizing;

  rumpleSideviewTitanosauridae({
    required this.prescribeRateArrowwormLivingroomset,
    required this.unbraidInsistenceGiantredpaintbrush,
    required this.beatSessionsRidgeling,
    required this.decryptClearcutNonprofit,
    required this.stifleMaintainGowencypressSensitizing,
  });




  factory rumpleSideviewTitanosauridae.fromJson(Map<String, dynamic> turnQuantifyHardcandyAfghani) {
    return rumpleSideviewTitanosauridae(
      prescribeRateArrowwormLivingroomset: turnQuantifyHardcandyAfghani[/*orderAmount*/'NFepTfPBxyKTq28sPhGgKA=='.pu_decrypt()] ?? 0,
      unbraidInsistenceGiantredpaintbrush: turnQuantifyHardcandyAfghani[/*orderId*/'RM+NRYFISR6YvLAG1/TN9Q=='.pu_decrypt()] ?? '',
      beatSessionsRidgeling: turnQuantifyHardcandyAfghani[/*signs*/'fuhHv+rQ+uxne5L2BO5wFg=='.pu_decrypt()] ?? '',
      decryptClearcutNonprofit: turnQuantifyHardcandyAfghani[/*userId*/'nX1sMbUSMB1OV9giIYYYFw=='.pu_decrypt()] ?? 0,
      stifleMaintainGowencypressSensitizing: turnQuantifyHardcandyAfghani[/*uuidString*/'KknYBh+VAzimvWH7DkUvrw=='.pu_decrypt()] ?? '',
    );
  }


}