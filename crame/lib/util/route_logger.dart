import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/util/store1/service/route_service.dart';

/// 路由日志工具类
class RouteLogger {
  static String? _lastRoute;

  /// 打印路由信息
  static void logRoute(Routing? routing) {
    if (routing == null) return;

    final currentRoute = routing.current;
    final previousRoute = routing.previous;
    final routeName = routing.route?.settings.name ?? 'unknown';
    final arguments = routing.route?.settings.arguments;
    
    // 判断路由类型
    final routeType = _determineRouteType(currentRoute, previousRoute, routeName);

    final buffer = StringBuffer();
    buffer.writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln('📍 [路由变化] $routeType');
    buffer.writeln('  当前路由: $currentRoute');

    RouteService.dingUploadRouteInfo(msg: '当前路由: $currentRoute');
    buffer.writeln('  路由名称: $routeName');
    if (previousRoute.isNotEmpty && previousRoute != currentRoute) {
      buffer.writeln('  上一个路由: $previousRoute');
    }
    if (arguments != null) {
      buffer.writeln('  路由参数: $arguments');
    }
    
    // 尝试判断是否是弹框或对话框
    if (routeName.contains('dialog') || routeName.contains('Dialog')) {
      buffer.writeln('  类型: 对话框');
    } else if (routeName.contains('bottomSheet') || routeName.contains('BottomSheet')) {
      buffer.writeln('  类型: 底部弹框');
    } else if (routeName.contains('snackbar') || routeName.contains('Snackbar')) {
      buffer.writeln('  类型: 提示消息');
    }
    
    buffer.writeln('═══════════════════════════════════════════════════════════');
    
    debugPrint(buffer.toString());
    _lastRoute = currentRoute;
  }

  /// 判断路由类型
  static String _determineRouteType(String? current, String previous, String routeName) {
    // 如果当前路由和上一个路由相同，可能是返回操作
    if (current == previous && _lastRoute != null && _lastRoute != current) {
      return '返回操作 (Back)';
    }
    
    // 如果当前路由是新的，可能是页面跳转
    if (current != previous && previous.isNotEmpty) {
      // 检查是否是替换操作（通过查看路由名称变化）
      if (routeName.startsWith('/')) {
        return '页面跳转 (Navigate)';
      }
    }
    
    // 默认判断
    if (routeName == '/unknown' || routeName.isEmpty) {
      return '未知操作';
    }
    
    // 尝试从路由名称判断
    if (routeName.toLowerCase().contains('dialog')) {
      return '对话框 (Dialog)';
    } else if (routeName.toLowerCase().contains('bottomsheet') || 
               routeName.toLowerCase().contains('bottom_sheet')) {
      return '底部弹框 (BottomSheet)';
    } else if (routeName.toLowerCase().contains('snackbar')) {
      return '提示消息 (Snackbar)';
    }
    
    return '页面跳转 (Navigate)';
  }

  /// 打印当前路由堆栈信息
  static void printRouteStack() {
    debugPrint('📚 [路由堆栈] 当前路由堆栈信息');
    try {
      final currentRoute = Get.currentRoute;
      final arguments = Get.arguments;
      debugPrint('   当前路由: $currentRoute');
      debugPrint('   路由参数: $arguments');
      debugPrint('   上一个路由: ${Get.previousRoute}');
    } catch (e) {
      debugPrint('   无法获取路由堆栈信息: $e');
    }
  }

  /// 获取真实的当前路由名称（通过 context）
  /// 这比 Get.currentRoute 更可靠，因为 GetX 在某些情况下不会正确更新路由信息
  static String? getCurrentRouteName(BuildContext context) {
    return ModalRoute.of(context)?.settings.name;
  }
}