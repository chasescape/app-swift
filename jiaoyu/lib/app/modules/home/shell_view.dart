import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import '../practice/practice_view.dart';
import '../profile/profile_view.dart';
import '../wrong_book/wrong_book_view.dart';
import 'home_view.dart';
import 'shell_controller.dart';

class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeView(),
      const PracticeView(),
      const WrongBookView(),
      const ProfileView(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() => pages[controller.tabIndex.value]),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: Container(
          height: 60,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x16071834),
                blurRadius: 22,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Obx(() {
            final selectedIndex = controller.tabIndex.value;

            return LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / 4;

                return Stack(
                  children: [
                    AnimatedPositioned(
                      key: const ValueKey('nav-sliding-indicator'),
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      left: itemWidth * selectedIndex + 3,
                      top: 3,
                      bottom: 3,
                      width: itemWidth - 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.deepBlue,
                          borderRadius: BorderRadius.circular(23),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26071A3D),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _NavItem(
                            key: const ValueKey('tab-home'),
                            icon: Icons.home_rounded,
                            label: '首页',
                            active: selectedIndex == 0,
                            onTap: () => _switchTab(0),
                          ),
                          _NavItem(
                            key: const ValueKey('tab-practice'),
                            icon: Icons.auto_stories_rounded,
                            label: '练习',
                            active: selectedIndex == 1,
                            onTap: () => _switchTab(1),
                          ),
                          _NavItem(
                            key: const ValueKey('tab-wrong-book'),
                            icon: Icons.fact_check_outlined,
                            label: '错题',
                            active: selectedIndex == 2,
                            onTap: () => _switchTab(2),
                          ),
                          _NavItem(
                            key: const ValueKey('tab-profile'),
                            icon: Icons.person_outline_rounded,
                            label: '我的',
                            active: selectedIndex == 3,
                            onTap: () => _switchTab(3),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          }),
        ),
      ),
    );
  }

  void _switchTab(int index) {
    if (controller.tabIndex.value == index) return;
    HapticFeedback.selectionClick();
    controller.switchTab(index);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            splashColor: active
                ? Colors.white.withValues(alpha: .12)
                : AppColors.blue.withValues(alpha: .08),
            highlightColor: Colors.transparent,
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    icon,
                    key: ValueKey(active),
                    size: 19,
                    color: active ? Colors.white : const Color(0xFF9BA6B7),
                  ),
                ),
                const SizedBox(width: 5),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : AppColors.muted,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
