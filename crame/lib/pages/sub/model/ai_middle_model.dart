import 'package:MMkBaseSDK/MMkBaseSDK.dart';

/// AI中间模型
class AiMiddleModel {
  /// 额外描述透明度
  final double subtitleExtraDescTransparency;

  /// 额外描述
  final String extraDesc;

  /// 折扣价格描述
  final String discountPriceDesc;

  /// 商品名称
  final String remakeName;

  /// 顶部标记
  final String topMark;

  /// 底部标记
  final String bottomMark;

  /// 价格
  final double price;

  /// 时效性（天数）
  final int timeliness;

  /// 单位（周/月/年）
  final String unit;

  /// 价格详细描述
  final String priceDesc;

  String get rightPriceDesc => discountPriceDesc.isNotEmpty
      ? discountPriceDesc
      : priceDesc;

  AiMiddleModel({
    required this.subtitleExtraDescTransparency,
    required this.extraDesc,
    required this.discountPriceDesc,
    required this.remakeName,
    required this.topMark,
    required this.bottomMark,
    required this.price,
    required this.timeliness,
    required this.unit,
    required this.priceDesc,
  });

  /// 从商品模型构建
  static AiMiddleModel fromCommodity(
      scrapBogasphodelCoccinellidae commodityModelDto) {
    /// 获取额外描述透明度
    final subtitleExtraDescTransparency =
        commodityModelDto.pursueBilgeUsneabarbata ?? 1.0;

    /// 获取额外描述
    final extraDesc =
        commodityModelDto.callinReorganisePerciformesTheresa ?? '';

    /// 获取折扣价格
    final discountPriceDesc = commodityModelDto.lowerShotglass ?? '';

    /// 获取商品名称
    final remakeName = commodityModelDto.inhabitButylateDime ?? '';

    /// 获取顶部标记
    final topMark = commodityModelDto.lumberQuaverFamilyaristolochiaceae ?? '';

    /// 获取底部标记
    final bottomMark =
        commodityModelDto.holloCatch_catchNeurosisProsimian ?? '';

    /// 获取价格
    final price =
        commodityModelDto.tubeSnuffitHogplum?.engageDamnOftennessSteppingwn ??
        0;

    /// 获取时效性
    final timeliness =
        commodityModelDto
            .tubeSnuffitHogplum
            ?.pointCommercializeShortsaphenousveinMyxinoidei ??
        7;

    /// 获取单位
    var unit = '';

    /// 如果时效性为7天，则单位为周
    if (timeliness == 7) {
      unit = '周';
    } else if (timeliness >= 28 && timeliness <= 31) {
      unit = '月';
    } else if (timeliness >= 365 && timeliness <= 400) {
      unit = '年';
    }

    /// 动态获取价格详细
    final priceDesc = discountPriceDesc.isNotEmpty
        ? discountPriceDesc
        : "¥${price}/$unit";

    return AiMiddleModel(
      subtitleExtraDescTransparency: subtitleExtraDescTransparency,
      extraDesc: extraDesc,
      discountPriceDesc: discountPriceDesc,
      remakeName: remakeName,
      topMark: topMark,
      bottomMark: bottomMark,
      price: price,
      timeliness: timeliness,
      unit: unit,
      priceDesc: priceDesc,
    );
  }
}
