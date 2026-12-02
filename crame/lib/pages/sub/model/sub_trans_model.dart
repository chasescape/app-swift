class SubTransModel {
  /// 来源位置
  final String fromPostion;

  /// 只有使用的时候才会进行传入  订阅页的模板id
  var templateId = '';

  var productId = '';

  var topID = '';

  var isFromAuto = false;
  SubTransModel({
    required this.fromPostion,
    this.templateId = '',
    this.productId = '',
    this.topID = '',
  });

  factory SubTransModel.fromJson(Map<String, dynamic> json) {
    return SubTransModel(
      fromPostion: json['fromPostion'],
      templateId: json['templateId'],
      productId: json['productId'],
      topID: json['topID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fromPostion': fromPostion,
      'templateId': templateId,
      'productId': productId,
      'topID': topID,
    };
  }
}
