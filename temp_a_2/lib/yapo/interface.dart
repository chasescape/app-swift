// *** [do change classname] ***
import 'env/app_env.dart';
import 'package:shared_preferences/shared_preferences.dart';

// interface 相当于协议，约定。不要随意增加方法和修改参数。
class Interface {
  Interface._();

  static Interface? _instance;

  factory Interface() {
    _instance ??= Interface._();
    return _instance!;
  }

  // prod | test
  String? env;
  // 用户登录态，在登录后或者开始从持久化读取。接口登录态处理直接读取这值
  String? authToken;
  // 从appConfig获取，接口加解密直接读取这值
  String? encryptKey;
  String? deviceId;

  /// 设置环境变量
  void setRunEnv({
    required String runEnv,
    required String apiUrl,
    required String h5Url,
    required String imUrl,
    required String logUrl,
    required String h5User,
    required String h5Privacy,
    String? geApiKey,
  }) {
    env = runEnv;

    // TODO A面配置
    final config = AppEnv();
    config.env = runEnv == 'prod' ? AppEnvType.product : AppEnvType.test;
    config.hostApi = apiUrl;
    config.hostH5 = h5Url;
    config.hostIM = imUrl;
    config.hostLog = logUrl;
    config.h5User = '$h5Url/$h5User';
    config.h5Privacy = '$h5Url/$h5Privacy';

    // TODO B面的配置
  }



  /// 仅初始化本地存储，启动无需登录或接口检查。
  Future<void> prevInitialize() async {
    await SharedPreferences.getInstance();
  }
}
