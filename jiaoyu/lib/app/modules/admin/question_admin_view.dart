import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_session_controller.dart';
import '../../data/question.dart';
import '../../data/subject.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import 'question_admin_controller.dart';

class QuestionAdminView extends GetView<QuestionAdminController> {
  const QuestionAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('题目后台', style: TextStyle(fontWeight: FontWeight.w900)),
            Text(
              '语文 · 数学 · 英语',
              style: TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '退出管理员后台',
            onPressed: () {
              Get.find<AdminSessionController>().logout();
              Get.offAllNamed(AppRoutes.login);
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('admin-add-question'),
        onPressed: () => _openEditor(context),
        backgroundColor: AppColors.deepBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('新建题目'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            const _AdminIntro(),
            const SizedBox(height: 14),
            Obx(
              () => Row(
                children: Subject.values
                    .map(
                      (subject) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: subject == Subject.english ? 0 : 8,
                          ),
                          child: _StatCard(
                            subject: subject,
                            count: controller.countFor(subject),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 42,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: '全部',
                      selected: controller.selectedFilter.value == null,
                      onTap: () => controller.selectFilter(null),
                    ),
                    ...Subject.values.map(
                      (subject) => _FilterChip(
                        label: subject.label,
                        selected: controller.selectedFilter.value == subject,
                        onTap: () => controller.selectFilter(subject),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              final questions = controller.filteredQuestions;
              if (questions.isEmpty) return const _EmptyQuestions();
              return Column(
                children: questions
                    .map(
                      (item) => _QuestionRow(
                        item: item,
                        onEdit: () => _openEditor(context, item),
                        onDelete: () => _confirmDelete(context, item),
                      ),
                    )
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openEditor(BuildContext context, [QuestionItem? item]) {
    if (item == null) {
      controller.beginAdd(controller.selectedFilter.value ?? Subject.math);
    } else {
      controller.beginEdit(item);
    }
    Get.bottomSheet(
      const _QuestionEditorSheet(),
      isScrollControlled: true,
      ignoreSafeArea: false,
      backgroundColor: Colors.transparent,
    );
  }

  void _confirmDelete(BuildContext context, QuestionItem item) {
    Get.dialog(
      AlertDialog(
        title: const Text('删除这道题？'),
        content: Text('“${item.title}”删除后将不再出现在练习中。'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () {
              controller.delete(item);
              Get.back();
            },
            child: const Text('确认删除'),
          ),
        ],
      ),
    );
  }
}

class _AdminIntro extends StatelessWidget {
  const _AdminIntro();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.deepBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.inventory_2_outlined, color: Colors.white, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '统一管理三科题目',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '测试数据已保留，新建或编辑后会直接同步到学生练习端。',
                  style: TextStyle(color: Color(0xFFBFCBE4), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.subject, required this.count});
  final Subject subject;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Icon(subject.icon, color: subject.color, size: 21),
          const SizedBox(height: 5),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          Text(subject.label, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.deepBlue,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.muted,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });
  final QuestionItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(13, 13, 7, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.subject.color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(item.subject.icon, color: item.subject.color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.typeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: item.subject.color,
                      ),
                    ),
                    if (item.isDemo) ...[
                      const SizedBox(width: 7),
                      const Text(
                        '测试数据',
                        style: TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('编辑')),
              PopupMenuItem(value: 'delete', child: Text('删除')),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyQuestions extends StatelessWidget {
  const _EmptyQuestions();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(child: Text('这个学科还没有题目')),
    );
  }
}

class _QuestionEditorSheet extends GetView<QuestionAdminController> {
  const _QuestionEditorSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Obx(
        () => ListView(
          padding: EdgeInsets.fromLTRB(
            18,
            14,
            18,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              controller.editingId.value == null ? '新建题目' : '编辑题目',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('学科'),
            const SizedBox(height: 7),
            SegmentedButton<Subject>(
              segments: Subject.values
                  .map(
                    (subject) => ButtonSegment(
                      value: subject,
                      icon: Icon(subject.icon, size: 17),
                      label: Text(subject.label),
                    ),
                  )
                  .toList(),
              selected: {controller.formSubject.value},
              onSelectionChanged: controller.editingId.value != null
                  ? null
                  : (value) => controller.formSubject.value = value.first,
            ),
            const SizedBox(height: 14),
            ..._subjectFields(),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                key: const ValueKey('admin-save-question'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  if (controller.save()) Get.back();
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('保存并同步到练习'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _subjectFields() => switch (controller.formSubject.value) {
    Subject.math => _mathFields(),
    Subject.chinese => _chineseFields(),
    Subject.english => _englishFields(),
  };

  List<Widget> _mathFields() => [
    _Dropdown<MathQuestionType>(
      label: '题型',
      value: controller.mathType.value,
      values: MathQuestionType.values,
      text: (value) => value.label,
      onChanged: (value) => controller.mathType.value = value,
    ),
    const SizedBox(height: 12),
    _TextField(label: '题目内容', controller: controller.title),
    if (controller.mathType.value == MathQuestionType.choice) ...[
      const SizedBox(height: 12),
      _TextField(
        label: '选项（每行一个）',
        controller: controller.optionsText,
        maxLines: 4,
      ),
    ],
    const SizedBox(height: 12),
    if (controller.mathType.value == MathQuestionType.judgement)
      _Dropdown<String>(
        label: '正确答案',
        value:
            controller.answer.text == 'false' || controller.answer.text == '错误'
            ? '错误'
            : '正确',
        values: const ['正确', '错误'],
        text: (value) => value,
        onChanged: (value) => controller.answer.text = value,
      )
    else
      _TextField(label: '正确答案', controller: controller.answer),
    const SizedBox(height: 12),
    _TextField(label: '答案解析', controller: controller.explanation, maxLines: 3),
    const SizedBox(height: 12),
    const _FieldLabel('答案图片（可选）'),
    const SizedBox(height: 7),
    Row(
      children: [
        Expanded(
          child: TextFormField(
            key: const ValueKey('admin-math-answer-image'),
            controller: controller.mathAnswerImage,
            decoration: const InputDecoration(hintText: '粘贴图片 URL 或选择本地图片'),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: '选择答案图片',
          onPressed: controller.pickMathAnswerImage,
          icon: const Icon(Icons.add_photo_alternate_outlined),
        ),
      ],
    ),
    if (controller.mathType.value == MathQuestionType.application) ...[
      const SizedBox(height: 7),
      const Text(
        '应用题提交答案后，会在答案解析下方显示这张图片。',
        style: TextStyle(fontSize: 11, color: AppColors.muted),
      ),
    ],
  ];

  List<Widget> _chineseFields() => [
    _Dropdown<ChineseQuestionType>(
      label: '题型',
      value: controller.chineseType.value,
      values: ChineseQuestionType.values,
      text: (value) => value.label,
      onChanged: (value) => controller.chineseType.value = value,
    ),
    if (controller.chineseType.value == ChineseQuestionType.reading) ...[
      const SizedBox(height: 12),
      _TextField(label: '阅读材料', controller: controller.passage, maxLines: 6),
    ],
    const SizedBox(height: 12),
    _TextField(label: '题目内容', controller: controller.title, maxLines: 3),
    if (controller.chineseType.value == ChineseQuestionType.choice) ...[
      const SizedBox(height: 12),
      _TextField(
        label: '选项（每行一个）',
        controller: controller.optionsText,
        maxLines: 4,
      ),
    ],
    const SizedBox(height: 12),
    _TextField(label: '正确答案', controller: controller.answer),
    const SizedBox(height: 12),
    _TextField(label: '答案解析', controller: controller.explanation, maxLines: 3),
  ];

  List<Widget> _englishFields() => [
    _TextField(label: '英文原句', controller: controller.title, maxLines: 3),
    const SizedBox(height: 12),
    _TextField(label: '单元 / 分类', controller: controller.unit),
    const SizedBox(height: 12),
    const _FieldLabel('英文原音频'),
    const SizedBox(height: 7),
    Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller.audioSource,
            decoration: const InputDecoration(hintText: '粘贴音频 URL 或选择本地文件'),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: '选择音频',
          onPressed: controller.pickAudio,
          icon: const Icon(Icons.audio_file_rounded),
        ),
      ],
    ),
    const SizedBox(height: 12),
    _TextField(
      label: '标准答案 / 跟读文本',
      controller: controller.answer,
      maxLines: 2,
    ),
    const SizedBox(height: 12),
    _TextField(
      label: '发音提示 / 评分要点',
      controller: controller.explanation,
      maxLines: 3,
    ),
  ];
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
  );
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.label,
    required this.controller,
    this.maxLines = 1,
  });
  final String label;
  final TextEditingController controller;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 7),
        TextFormField(
          key: ValueKey('admin-field-$label'),
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: '请输入$label'),
        ),
      ],
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.text,
    required this.onChanged,
  });
  final String label;
  final T value;
  final List<T> values;
  final String Function(T) text;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 7),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: values
              .map(
                (item) =>
                    DropdownMenuItem(value: item, child: Text(text(item))),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ],
    );
  }
}
