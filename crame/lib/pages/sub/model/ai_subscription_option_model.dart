/// 订阅选项模型
class AiSubscriptionOptionModel {
  /// 选项索引
  final int index;

  /// 标签（如"最受欢迎"）
  final String? tag;

  /// 标题
  final String title;

  /// 副标题
  final String? subtitle;

  /// 价格
  final String price;

  /// 价格单位（如"/周"、"/年"）
  final String priceUnit;

  /// 原价
  final String? originalPrice;

  /// 周价格（用于年订阅显示周价格）
  final String? weeklyPrice;

  AiSubscriptionOptionModel({
    required this.index,
    this.tag,
    required this.title,
    this.subtitle,
    required this.price,
    required this.priceUnit,
    this.originalPrice,
    this.weeklyPrice,
  });
}

