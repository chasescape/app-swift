import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import '../../routes/app_routes.dart';
import 'profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ProfileTopBar(),
          const SizedBox(height: 11),
          _ProfileIdentity(onEdit: () => _showEditProfileSheet(context)),
          const SizedBox(height: 12),
          const _LearningOverviewCard(),
          const SizedBox(height: 12),
          const Text(
            '设置',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          _SettingsGroup(
            items: [
              _SettingsItem(
                key: const ValueKey('profile-reminder-row'),
                icon: Icons.notifications_none_rounded,
                title: '学习提醒',
                subtitle: '每天 19:30',
                onTap: () => _showReminderSheet(context),
              ),
              _SettingsItem(
                key: const ValueKey('profile-privacy-policy'),
                icon: Icons.privacy_tip_outlined,
                title: '隐私政策',
                subtitle: '查看个人信息处理规则',
                onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
              ),
              _SettingsItem(
                key: const ValueKey('profile-user-agreement'),
                icon: Icons.description_outlined,
                title: '用户协议',
                subtitle: '查看服务使用条款',
                onTap: () => Get.toNamed(AppRoutes.userAgreement),
              ),
              _SettingsItem(
                key: const ValueKey('profile-feedback-row'),
                icon: Icons.chat_bubble_outline_rounded,
                title: '意见反馈',
                subtitle: '提交问题或功能建议',
                onTap: () => Get.toNamed(AppRoutes.feedback),
              ),
              _SettingsItem(
                key: const ValueKey('profile-about-row'),
                icon: Icons.info_outline_rounded,
                title: '关于我们',
                subtitle: '小宇学习 · 版本 1.0.0',
                onTap: () => Get.toNamed(AppRoutes.about),
              ),
              _SettingsItem(
                key: const ValueKey('profile-logout-row'),
                icon: Icons.logout_rounded,
                title: '退出登录',
                subtitle: '退出当前学生账号',
                onTap: _confirmLogout,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        title: const Text('退出登录？'),
        content: const Text('退出后需要重新登录才能继续学习。'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('取消')),
          FilledButton(
            key: const ValueKey('profile-confirm-logout'),
            onPressed: () => Get.offAllNamed(AppRoutes.login),
            child: const Text('退出登录'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    final nameController = TextEditingController(
      text: controller.studentName.value,
    );
    final gradeController = TextEditingController(text: controller.grade.value);
    Get.bottomSheet(
      _ProfileSheet(
        title: '编辑学生资料',
        child: Column(
          children: [
            const _AvatarEditor(),
            const SizedBox(height: 16),
            _SheetTextField(
              controller: nameController,
              icon: Icons.badge_rounded,
              label: '学生姓名',
            ),
            const SizedBox(height: 12),
            _SheetTextField(
              controller: gradeController,
              icon: Icons.school_rounded,
              label: '年级',
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                key: const ValueKey('profile-save-button'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  controller.updateStudent(
                    name: nameController.text,
                    gradeText: gradeController.text,
                  );
                  Get.back();
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('保存资料'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showReminderSheet(BuildContext context) {
    Get.bottomSheet(
      _ProfileSheet(
        title: '学习提醒',
        child: Obx(
          () => Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            child: SwitchListTile(
              key: const ValueKey('profile-reminder-switch'),
              value: controller.reminderEnabled.value,
              onChanged: controller.setReminder,
              activeThumbColor: AppColors.blue,
              title: const Text(
                '每天 19:30 提醒学习',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              subtitle: const Text('后续可以接系统通知权限'),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '个人中心',
                style: TextStyle(
                  fontSize: 23,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  letterSpacing: -.5,
                ),
              ),
              SizedBox(height: 3),
              Text(
                '学习档案与成长反馈',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
        _OnlineBadge(),
      ],
    );
  }
}

class _OnlineBadge extends StatelessWidget {
  const _OnlineBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 7, height: 7),
            ),
            SizedBox(width: 6),
            Text(
              '状态良好',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileIdentity extends GetView<ProfileController> {
  const _ProfileIdentity({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 82,
                height: 82,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.blue, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18315FF4),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipOval(child: const _ProfileAvatarImage()),
              ),
              Positioned(
                right: -3,
                bottom: -2,
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: IconButton.filled(
                    key: const ValueKey('profile-edit-icon'),
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.deepBlue,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 2),
                    ),
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_rounded, size: 13),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(
            () => Column(
              children: [
                Text(
                  controller.studentName.value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      controller.grade.value,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                          SizedBox(width: 3),
                          Text(
                            '连续学习 9 天',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatarImage extends GetView<ProfileController> {
  const _ProfileAvatarImage();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bytes = controller.avatarBytes.value;
      return ColoredBox(
        color: AppColors.softBlue,
        child: bytes == null
            ? Image.asset(
                'assets/images/blue-study-buddy.png',
                fit: BoxFit.cover,
                alignment: const Alignment(.08, -.1),
              )
            : Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => Image.asset(
                  'assets/images/blue-study-buddy.png',
                  fit: BoxFit.cover,
                  alignment: const Alignment(.08, -.1),
                ),
              ),
      );
    });
  }
}

class _AvatarEditor extends GetView<ProfileController> {
  const _AvatarEditor();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          Container(
            width: 92,
            height: 92,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.blue, width: 2),
            ),
            child: const ClipOval(child: _ProfileAvatarImage()),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('profile-avatar-picker'),
                onPressed: controller.isPickingAvatar.value
                    ? null
                    : controller.pickAvatar,
                icon: controller.isPickingAvatar.value
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 17),
                label: Text(
                  controller.avatarBytes.value == null ? '选择头像' : '更换头像',
                ),
              ),
              if (controller.avatarBytes.value != null)
                TextButton(
                  key: const ValueKey('profile-avatar-reset'),
                  onPressed: controller.resetAvatar,
                  child: const Text('恢复默认'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LearningOverviewCard extends StatelessWidget {
  const _LearningOverviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  '本周学习',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              _GoalPill(),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '4',
                        style: TextStyle(
                          fontSize: 32,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          letterSpacing: -1,
                        ),
                        children: [
                          TextSpan(
                            text: ' 小时 ',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(text: '20'),
                          TextSpan(
                            text: ' 分钟',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '距离 6 小时目标还差 1 小时 40 分钟',
                      style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 54,
                      height: 54,
                      child: CircularProgressIndicator(
                        value: .72,
                        strokeWidth: 6,
                        backgroundColor: AppColors.line,
                        color: AppColors.blue,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    const Text(
                      '72%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _OverviewMetric(value: '18', label: '完成练习'),
              ),
              _MetricDivider(),
              Expanded(
                child: _OverviewMetric(value: '86%', label: '平均正确率'),
              ),
              _MetricDivider(),
              Expanded(
                child: _OverviewMetric(value: '5 天', label: '本周活跃'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalPill extends StatelessWidget {
  const _GoalPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.deepBlue,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        '目标 6h',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 24,
      child: VerticalDivider(width: 1, thickness: 1),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.items});

  final List<_SettingsItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            items[index],
            if (index != items.length - 1)
              const Padding(
                padding: EdgeInsets.only(left: 52),
                child: Divider(height: 1),
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.blue),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSheet extends StatelessWidget {
  const _ProfileSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 13),
            child,
          ],
        ),
      ),
    );
  }
}

class _SheetTextField extends StatelessWidget {
  const _SheetTextField({
    required this.controller,
    required this.icon,
    required this.label,
  });

  final TextEditingController controller;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
      ),
    );
  }
}
