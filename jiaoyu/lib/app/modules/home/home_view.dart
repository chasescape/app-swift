import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/subject.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import 'shell_controller.dart';

class HomeView extends GetView<ShellController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '你好，小宇',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    '今天先从跟读热身',
                    style: TextStyle(
                      fontSize: 23,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.6,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: const Center(
                child: Text(
                  '宇',
                  style: TextStyle(
                    color: AppColors.blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _CoachCard(onTap: () => controller.openPractice(Subject.english)),
        const SizedBox(height: 18),
        const _SectionTitle(title: '学习概览', action: '本周'),
        const SizedBox(height: 9),
        const Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.schedule_rounded,
                value: '1.5',
                unit: '小时',
                label: '今日学习',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.local_fire_department_rounded,
                value: '9',
                unit: '天',
                label: '连续学习',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _SectionTitle(title: '课程入口', action: '全部课程'),
        const SizedBox(height: 9),
        Row(
          children: Subject.values.map((subject) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: subject == Subject.english ? 0 : 8,
                ),
                child: _SubjectCard(
                  subject: subject,
                  onTap: () => controller.openPractice(subject),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        const _SectionTitle(title: '今日计划', action: '3 项任务'),
        const SizedBox(height: 9),
        StudyPlanTile(
          key: const ValueKey('plan-math'),
          title: '数学题库',
          subtitle: '12 道 · 已完成 62%',
          percent: .62,
          color: AppColors.blue,
          icon: Icons.calculate_outlined,
          onTap: () => Get.toNamed(AppRoutes.questionBank),
        ),
        StudyPlanTile(
          key: const ValueKey('plan-chinese'),
          title: '语文填空',
          subtitle: '古诗词与词语搭配',
          percent: .45,
          color: AppColors.lavender,
          icon: Icons.edit_note_outlined,
          onTap: () => controller.openPractice(Subject.chinese),
        ),
        StudyPlanTile(
          key: const ValueKey('plan-english'),
          title: '英语跟读',
          subtitle: '5 个句子 · 目标 90 分',
          percent: .78,
          color: AppColors.green,
          icon: Icons.graphic_eq_rounded,
          onTap: () => controller.openPractice(Subject.english),
        ),
      ],
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blue,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 150,
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -18,
                child: Opacity(
                  opacity: .96,
                  child: Image.asset(
                    'assets/images/blue-study-buddy.png',
                    width: 158,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const Positioned(left: 16, top: 16, child: _StatusPill()),
              const Positioned(
                left: 16,
                bottom: 41,
                child: Text(
                  'AI 跟读教练',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.3,
                  ),
                ),
              ),
              const Positioned(
                left: 16,
                bottom: 19,
                child: Text(
                  '完成 5 个句子 · 约 8 分钟',
                  style: TextStyle(color: Color(0xFFD8E1FF), fontSize: 11.5),
                ),
              ),
              const Positioned(
                right: 14,
                top: 14,
                child: Icon(
                  Icons.arrow_outward_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Row(
        children: [
          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 15),
          SizedBox(width: 4),
          Text(
            '继续学习',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.action});

  final String title;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
        Text(
          action,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.softBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: AppColors.blue),
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                  children: [
                    TextSpan(
                      text: ' $unit',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject, required this.onTap});

  final Subject subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = switch (subject) {
      Subject.chinese => (const Color(0xFFFFEEF0), AppColors.coral),
      Subject.math => (const Color(0xFFFFF5DF), AppColors.amber),
      Subject.english => (AppColors.softBlue, AppColors.blue),
    };
    return Material(
      color: colors.$1,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: SizedBox(
          height: 96,
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(subject.icon, size: 16, color: colors.$2),
                ),
                const Spacer(),
                Text(
                  subject.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  subject == Subject.english ? '跟读训练' : '专项练习',
                  style: const TextStyle(fontSize: 9.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudyPlanTile extends StatelessWidget {
  const StudyPlanTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.percent,
    required this.color,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final double percent;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 19, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          Text(
                            '${(percent * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          minHeight: 3.5,
                          value: percent,
                          backgroundColor: AppColors.line,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
