import 'package:flutter/material.dart';
import 'package:temp_a_2/yapo/interface.dart';
import 'yapo/app.dart';
// 这个页面格式固定，不要随便改逻辑顺序，增加参数
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initConfig();
  await Interface().prevInitialize();
  runApp(const MyApp());
}


void initConfig() {
  Interface().setRunEnv(
    runEnv: 'prod',
    apiUrl: 'https://app.templa.xyz',
    h5Url: 'https://h5.templa.xyz',
    imUrl: 'https://im.wikkelive.com',
    logUrl: 'https://log.templa.xyz',
    h5User: 'xxx_user.html',
    h5Privacy: 'xxx_privacy.html',
    geApiKey: '',
  );
}