
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_info.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_manager.dart';

class DataBaseManager {
  static Future<void> setup() async {
    final directory = await getApplicationDocumentsDirectory();

    await Hive.initFlutter(directory.path);

    Hive.registerAdapter(UserPhotoRecordInfoAdapter());

    await Hive.openBox<UserPhotoRecordInfo>(userPhotoRecordManager);
    await Hive.openBox<UserPhotoRecordInfo>(userPhotoRecordManagerNoLimite);
  }
}
