import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';

class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<FeedbackView> {
  final contentController = TextEditingController();
  final contactController = TextEditingController();
  String category = '功能建议';

  @override
  void dispose() {
    contentController.dispose();
    contactController.dispose();
    super.dispose();
  }

  void submit() {
    if (contentController.text.trim().isEmpty) {
      Get.snackbar('请填写反馈内容', '描述一下遇到的问题或你的建议。');
      return;
    }
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('意见反馈')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '反馈类型',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['功能建议', '内容问题', '使用故障', '其他']
                        .map(
                          (item) => ChoiceChip(
                            label: Text(item),
                            selected: category == item,
                            onSelected: (_) => setState(() => category = item),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '反馈内容',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('feedback-content'),
                    controller: contentController,
                    minLines: 6,
                    maxLines: 10,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: '请详细描述问题、出现步骤或你的建议',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '联系方式（选填）',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: contactController,
                    decoration: const InputDecoration(
                      hintText: '手机号或邮箱，便于我们回复',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('feedback-submit'),
                      onPressed: submit,
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('提交反馈'),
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
