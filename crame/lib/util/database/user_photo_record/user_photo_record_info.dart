import 'package:hive/hive.dart';

part 'user_photo_record_info.g.dart';

@HiveType(typeId: 1)
class UserPhotoRecordInfo extends HiveObject {
  @HiveField(0)
  final String? sourceUrl;

  @HiveField(1)
  final String? photoMd5;

  UserPhotoRecordInfo({this.sourceUrl, this.photoMd5});

  @override
  String toString() {
    return 'UserPhotoRecordInfo(key: $key, sourceUrl: $sourceUrl, photoMd5: $photoMd5)'; // 调试打印时使用，方便查看数据
  }
}
