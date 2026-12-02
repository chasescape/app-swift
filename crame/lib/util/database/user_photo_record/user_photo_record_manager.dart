import 'package:hive/hive.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_info.dart';

/// 限制人脸的模型
String userPhotoRecordManager = "user_photo_record_manager";

class UserPhotoRecordManager {
  static final UserPhotoRecordManager _singleton = UserPhotoRecordManager._internal();

  factory UserPhotoRecordManager() {
    return _singleton;
  }

  UserPhotoRecordManager._internal();

  final box = Hive.box<UserPhotoRecordInfo>(userPhotoRecordManager);

  add(String sourceUrl, String photoMd5) async {
    final model = UserPhotoRecordInfo(sourceUrl: sourceUrl, photoMd5: photoMd5);

    // box.put(md5, model);
    box.add(model);
  }

  List<UserPhotoRecordInfo> get() {
    final value = box.values;

    return value.toList();
  }

  Future<void> delete(UserPhotoRecordInfo? model) async {
    if (model != null) {
      await model.delete();
    }
  }
}


/// 不限制人脸的模型
String userPhotoRecordManagerNoLimite = "user_photo_record_manager_no_limite";

class UserPhotoRecordManagerNoLimite {
  static final UserPhotoRecordManagerNoLimite _singleton = UserPhotoRecordManagerNoLimite._internal();

  factory UserPhotoRecordManagerNoLimite() {
    return _singleton;
  }

  UserPhotoRecordManagerNoLimite._internal();

  final box = Hive.box<UserPhotoRecordInfo>(userPhotoRecordManagerNoLimite);

  add(String sourceUrl, String photoMd5) async {
    final model = UserPhotoRecordInfo(sourceUrl: sourceUrl, photoMd5: photoMd5);

    // box.put(md5, model);
    box.add(model);
  }

  List<UserPhotoRecordInfo> get() {
    final value = box.values;

    return value.toList();
  }

  Future<void> delete(UserPhotoRecordInfo? model) async {
    if (model != null) {
      await model.delete();
    }
  }
}
