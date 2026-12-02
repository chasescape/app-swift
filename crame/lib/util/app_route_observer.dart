import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 自定义路由观察者，用于监听所有路由变化（包括弹框和对话框）
class CustomRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logRouteChange('推送路由 (Push)', route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logRouteChange('弹出路由 (Pop)', route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      _logRouteChange('替换路由 (Replace)', newRoute, oldRoute);
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _logRouteChange('移除路由 (Remove)', route, previousRoute);
  }

  /// 打印路由变化日志
  void _logRouteChange(String action, Route<dynamic> route, Route<dynamic>? previousRoute) {
    final routeName = route.settings.name ?? 'unknown';
    final arguments = route.settings.arguments;
    final previousRouteName = previousRoute?.settings.name ?? 'none';
    
    // 判断路由类型
    String routeType = '页面';
    if (route is DialogRoute) {
      routeType = '对话框';
    } else if (route is PopupRoute) {
      routeType = '弹框';
    } else if (route.settings.name?.contains('bottomSheet') == true ||
               route.settings.name?.contains('dialog') == true ||
               route.settings.name?.contains('snackbar') == true) {
      routeType = '弹框/对话框';
    }

    final buffer = StringBuffer();
    buffer.writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln('📍 [$routeType] $action');
    buffer.writeln('  当前路由: $routeName');
    if (previousRouteName != 'none') {
      buffer.writeln('  上一个路由: $previousRouteName');
    }
    if (arguments != null) {
      buffer.writeln('  路由参数: $arguments');
    }
    // 如果是 GetX 路由，打印额外的路由信息
    try {
      final currentRoute = Get.currentRoute;
      if (currentRoute.isNotEmpty && currentRoute != routeName) {
        buffer.writeln('  GetX当前路由: $currentRoute');
      }
    } catch (e) {
      // 忽略错误
    }
    buffer.writeln('═══════════════════════════════════════════════════════════');
    
    debugPrint(buffer.toString());
  }
}

class AppRouteObserver {
  //这是实际上的路由监听器，使用自定义的观察者
  static final CustomRouteObserver _routeObserver = CustomRouteObserver();
  //这是个单例
  static final AppRouteObserver _appRouteObserver =
      AppRouteObserver._internal();

  AppRouteObserver._internal();
  //通过单例的get方法轻松获取路由监听器
  CustomRouteObserver get routeObserver {
    return _routeObserver;
  }

  factory AppRouteObserver() {
    return _appRouteObserver;
  }
}
