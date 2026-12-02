// 大眼程度 瘦脸程度 磨皮程度 美白程度
enum BeatutyEnum {
  /// 大眼程度
  bigEye,

  /// 瘦脸程度
  slimFace,

  /// 磨皮程度
  skinSmooth,

  /// 美白程度
  white,
}

extension BeatutyEnumExtension on BeatutyEnum {
  String get name {
    switch (this) {
      case BeatutyEnum.bigEye:
        return '大眼';
      case BeatutyEnum.slimFace:
        return '瘦脸';
      case BeatutyEnum.skinSmooth:
        return '磨皮';
      case BeatutyEnum.white:
        return '美白';
      default:
        return '';
    }
  }
}

enum FilterSelectType {

  /// 滤镜
  filter,

  /// 美颜
  faceBeau,

  /// 口红
  mouthColor,
}

extension FilterSelectTypeExtension on FilterSelectType {
  String get name {
    switch (this) {
      case FilterSelectType.filter:
        return '滤镜';
      case FilterSelectType.faceBeau:
        return 'Ai美颜';
      case FilterSelectType.mouthColor:
        return '唇色';
    }
  }
}