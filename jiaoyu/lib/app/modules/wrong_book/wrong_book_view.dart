import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/wrong_book_controller.dart';
import '../../data/wrong_question.dart';
import '../../theme/app_colors.dart';
import '../../widgets/page_header.dart';
import '../../widgets/practice_widgets.dart';

class WrongBookView extends GetView<WrongBookController> {
  const WrongBookView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        const PageHeader(title: '错题本', subtitle: '自动沉淀薄弱题，复习时优先练'),
        const SizedBox(height: 14),
        Obx(
          () => Row(
            children: [
              _StatCard(
                label: '待复习',
                value: '${controller.reviewingCount}',
                selected:
                    controller.selectedStatus.value ==
                    WrongQuestionStatus.reviewing,
                onTap: () =>
                    controller.selectStatus(WrongQuestionStatus.reviewing),
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: '已掌握',
                value: '${controller.masteredCount}',
                selected:
                    controller.selectedStatus.value ==
                    WrongQuestionStatus.mastered,
                onTap: () =>
                    controller.selectStatus(WrongQuestionStatus.mastered),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final items = controller.filteredItems;
          if (items.isEmpty) {
            return _EmptyWrongBook(status: controller.selectedStatus.value);
          }
          return Column(
            children: items
                .map((item) => _WrongQuestionActionTile(item: item))
                .toList(),
          );
        }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.deepBlue : Colors.white,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WrongQuestionActionTile extends GetView<WrongBookController> {
  const _WrongQuestionActionTile({required this.item});

  final WrongQuestion item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              QuestionBadge(text: item.subject),
              const SizedBox(width: 8),
              QuestionBadge(text: item.tag),
              const Spacer(),
              _StatusPill(mastered: item.mastered),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.detail,
            style: const TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 10),
          Text(
            '解析：${item.answer}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 11),
          SizedBox(
            height: 42,
            width: double.infinity,
            child: FilledButton.icon(
              key: ValueKey('master-${item.title}'),
              style: FilledButton.styleFrom(
                backgroundColor: item.mastered
                    ? AppColors.softBlue
                    : AppColors.deepBlue,
                foregroundColor: item.mastered ? AppColors.blue : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              onPressed: () => controller.setMastered(item, !item.mastered),
              icon: Icon(
                item.mastered
                    ? Icons.replay_rounded
                    : Icons.check_circle_rounded,
              ),
              label: Text(item.mastered ? '重新复习' : '标记掌握'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.mastered});

  final bool mastered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: mastered ? const Color(0xFFEAFBF1) : const Color(0xFFFFF5DF),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        mastered ? '已掌握' : '待复习',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: mastered ? AppColors.green : const Color(0xFFAD7411),
        ),
      ),
    );
  }
}

class _EmptyWrongBook extends StatelessWidget {
  const _EmptyWrongBook({required this.status});

  final WrongQuestionStatus status;

  @override
  Widget build(BuildContext context) {
    final mastered = status == WrongQuestionStatus.mastered;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(
            mastered ? Icons.emoji_events_rounded : Icons.task_alt_rounded,
            size: 42,
            color: mastered ? AppColors.amber : AppColors.green,
          ),
          const SizedBox(height: 10),
          Text(
            mastered ? '还没有已掌握题目' : '待复习清空啦',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            mastered ? '复习后可以把题目标记为掌握' : '继续保持，新的错题会自动进入这里',
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
