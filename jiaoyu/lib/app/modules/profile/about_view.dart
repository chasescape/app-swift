import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于我们')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.line),
              ),
              child: const Column(
                children: [
                  _AboutLogo(),
                  SizedBox(height: 14),
                  Text(
                    '小宇学习',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text('版本 1.0.0', style: TextStyle(color: AppColors.muted)),
                  SizedBox(height: 22),
                  Divider(),
                  SizedBox(height: 18),
                  Text(
                    '小宇学习是一款面向小学生的学习辅助应用，提供语文、数学、英语练习、错题复习和英语跟读等功能。我们希望用清晰、轻松的学习体验，帮助孩子建立稳定的学习节奏。',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.75,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    '如有问题或建议，请通过“我的－意见反馈”联系我们。',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutLogo extends StatelessWidget {
  const _AboutLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Icon(
        Icons.auto_stories_rounded,
        size: 38,
        color: AppColors.blue,
      ),
    );
  }
}
