import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import '../../routes/app_routes.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 36,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 460),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.softBlue,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.school_outlined,
                                color: AppColors.blue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              '欢迎回来',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              '找到最适合孩子的学习节奏',
                              style: TextStyle(color: AppColors.muted),
                            ),
                            const SizedBox(height: 18),
                            _InputField(
                              icon: Icons.person_outline_rounded,
                              hint: '手机号 / 学号',
                              onChanged: controller.studentId.call,
                            ),
                            const SizedBox(height: 12),
                            _InputField(
                              icon: Icons.lock_outline_rounded,
                              hint: '密码',
                              obscureText: true,
                              onChanged: controller.password.call,
                            ),
                            const SizedBox(height: 16),
                            const _AgreementCheck(),
                            const SizedBox(height: 14),
                            Obx(
                              () => SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  key: const ValueKey('student-login-button'),
                                  onPressed: controller.acceptedTerms.value
                                      ? controller.login
                                      : null,
                                  icon: const Icon(Icons.login_rounded),
                                  label: const Text('开始学习'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton.icon(
                        key: const ValueKey('admin-entry'),
                        onPressed: () => Get.toNamed(AppRoutes.adminLogin),
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 18,
                        ),
                        label: const Text('管理员入口'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AgreementCheck extends GetView<LoginController> {
  const _AgreementCheck();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: Checkbox(
              key: const ValueKey('terms-checkbox'),
              value: controller.acceptedTerms.value,
              onChanged: controller.setAcceptedTerms,
              activeColor: AppColors.blue,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  '我已阅读并同意',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                _AgreementLink(
                  text: '《用户协议》',
                  onTap: () => Get.toNamed(AppRoutes.userAgreement),
                ),
                const Text(
                  '和',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                _AgreementLink(
                  text: '《隐私政策》',
                  onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AgreementLink extends StatelessWidget {
  const _AgreementLink({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.blue,
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.icon,
    required this.hint,
    required this.onChanged,
    this.obscureText = false,
  });

  final IconData icon;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscureText,
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 20, color: AppColors.muted),
        hintText: hint,
      ),
    );
  }
}
