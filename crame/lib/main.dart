import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:ttfluttersdk/main_insert.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/route/route_pages.dart';
import 'package:ttfluttersdk/util/store1/pre_tool.dart';
import 'package:ttfluttersdk/util/app_route_observer.dart';
import 'package:ttfluttersdk/util/database/data_base_manager.dart';
import 'package:ttfluttersdk/util/route_logger.dart';

void main() async {
  print("ttfluttersdk main.dart");
  await WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await RudbeckiahirtaNoodle.rambleonHabenariabifoliaLysenko();

  //数据库
  await DataBaseManager.setup();
  
  /// 
  var toggleSwitch = MainInsert.getWithNoamrSwitch();
  print('toggleSwitch: $toggleSwitch');
 
   
  // 配置 EasyLoading
  _configEasyLoading();

  final isFirstLoadApplication = await PreTool.getIsFirstLoadApplication();

    await SentryFlutter.init(
    (options) {
      options.dsn = 'https://1d043a61e30d4f9686773497c637547d@testsentry.jidiandian.cn/36';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
    },
    appRunner: () => runApp(MyApp(isFirstLoadApplication: isFirstLoadApplication)),
  );
  // https://1d043a61e30d4f9686773497c637547d@testsentry.jidiandian.cn/36

  
}

/// 配置 EasyLoading 全局设置
void _configEasyLoading() {
  EasyLoading.instance
    ..displayDuration =
        const Duration(seconds: 2) //关闭
    ..maskType = EasyLoadingMaskType
        .clear // 显示黑色遮罩，禁止交互
    ..userInteractions =
        false // 禁止用户交互
    ..dismissOnTap = false; // 点击不关闭
}

class MyApp extends StatelessWidget {
  final bool isFirstLoadApplication;
  MyApp({super.key, required this.isFirstLoadApplication});

  getRoute() {
    return RouteName.mlCopy;
    if (isFirstLoadApplication) {
      return RouteName.entryInit;
    } else {
        return RouteName.tabMain;
    }
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(389, 843),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        title: 'Aimyan',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        getPages: RoutePages.pages,
        initialRoute: getRoute(),
        navigatorObservers: [AppRouteObserver().routeObserver],
        builder: EasyLoading.init(),
        defaultTransition: Transition.rightToLeft,
        // 路由监听回调，打印所有路由变化
        routingCallback: (routing) {
          RouteLogger.logRoute(routing);
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
      ),
      body: Center(child: const Text('text1')),
    );
  }
}
