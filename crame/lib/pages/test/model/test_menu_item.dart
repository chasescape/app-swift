/// 测试页面菜单项类型枚举
enum TestMenuItemType {
  entryInit, // 引导页面
  subPage,   // 订阅页
  payPage,   // 付费页
  other,
  msgAreaEditor, // 消息区域编辑
}

/// 测试页面菜单项模型
class TestMenuItem {
  final String title;
  final TestMenuItemType type;

  const TestMenuItem({
    required this.title,
    required this.type,
  });
}

