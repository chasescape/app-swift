/// AI功能特性项模型
class AiFeatureItemModel {
  /// 功能描述文本
  final String text;
  final bool isTitle;
  final bool isHasXing; // 是否有星号 代表是否有☑️符号
  final bool isExtra;

  AiFeatureItemModel({
    required this.text,
    this.isTitle = false,
    this.isHasXing = false,
    this.isExtra = false,
  });
}

