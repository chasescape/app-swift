import 'package:get_storage/get_storage.dart';

class CountDownStorage {
  static final _box = GetStorage();

  /* 读过期时间（秒时间戳）*/
  static int? getExpireAt() => _box.read<int>('code_expire_at');

  /* 写过期时间 */
  static Future<void> setExpireAt(int ts) async =>
      await _box.write('code_expire_at', ts);

  /* 删过期时间 */
  static Future<void> clearExpireAt() async =>
      await _box.remove('code_expire_at');
}
