import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/subject.dart';
import '../../data/question.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/page_header.dart';
import '../../widgets/practice_widgets.dart';
import '../../widgets/segmented_selector.dart';
import 'practice_controller.dart';

class PracticeView extends GetView<PracticeController> {
  const PracticeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        const PageHeader(title: '练习中心', subtitle: '按学科选择不同题型与训练方式'),
        const SizedBox(height: 14),
        Obx(
          () => SegmentedSelector<Subject>(
            values: Subject.values,
            selected: controller.subject.value,
            label: (item) => item.label,
            onChanged: controller.selectSubject,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: switch (controller.subject.value) {
              Subject.math => const MathPracticePanel(),
              Subject.chinese => const ChinesePracticePanel(),
              Subject.english => const EnglishPracticePanel(),
            },
          ),
        ),
      ],
    );
  }
}

class MathPracticePanel extends GetView<PracticeController> {
  const MathPracticePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final question = controller.currentMathQuestion;
      final isChoice = question.type == MathQuestionType.choice;
      final isJudgement = question.type == MathQuestionType.judgement;
      return PracticeCard(
        icon: Icons.calculate_rounded,
        title: '数学题库',
        subtitle:
            '第 ${controller.mathIndex.value + 1}/${controller.mathQuestions.length} 题 · 答错会自动进错题本',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuestionBadge(text: question.typeLabel),
            const SizedBox(height: 12),
            Text(
              question.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 13),
            if (isChoice)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: question.options.map((item) {
                  final selected = controller.selectedMathAnswer.value == item;
                  final right = item == question.answer;
                  return ChoiceChip(
                    label: Text(item),
                    selected: selected,
                    selectedColor: right
                        ? const Color(0xFFDDF8E9)
                        : const Color(0xFFFFE1DC),
                    onSelected: (_) => controller.submitMath(item),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? (right
                                ? Colors.green.shade700
                                : Colors.red.shade700)
                          : AppColors.ink,
                    ),
                  );
                }).toList(),
              )
            else if (isJudgement)
              Row(
                children: [
                  Expanded(
                    child: _AnswerButton(
                      label: '正确',
                      icon: Icons.check_rounded,
                      selected:
                          controller.selectedJudgementAnswer.value == true,
                      good: controller.selectedJudgementAnswer.value == true,
                      onTap: () => controller.submitJudgement(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AnswerButton(
                      label: '错误',
                      icon: Icons.close_rounded,
                      selected:
                          controller.selectedJudgementAnswer.value == false,
                      good: false,
                      onTap: () => controller.submitJudgement(false),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  TextField(
                    key: ValueKey('math-${controller.mathIndex.value}'),
                    onChanged: controller.mathTextAnswer.call,
                    enabled: !controller.mathAnswered,
                    keyboardType: question.type == MathQuestionType.calculation
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.multiline,
                    maxLines: question.type == MathQuestionType.application
                        ? 3
                        : 1,
                    decoration: InputDecoration(
                      hintText: question.type == MathQuestionType.application
                          ? '写下算式和答案'
                          : '输入计算结果',
                      filled: true,
                      fillColor: const Color(0xFFF7FAFD),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!controller.mathAnswered)
                    PrimaryButton(
                      label: '提交答案',
                      icon: Icons.send_rounded,
                      onTap: controller.submitMathText,
                    ),
                ],
              ),
            _MathFeedback(question: question),
            if (controller.mathAnswered) ...[
              const SizedBox(height: 14),
              PrimaryButton(
                label: controller.hasNextMath ? '下一题' : '再练一组',
                icon: Icons.arrow_forward_rounded,
                onTap: controller.nextMathQuestion,
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _MathFeedback extends GetView<PracticeController> {
  const _MathFeedback({required this.question});

  final MathQuestion question;

  @override
  Widget build(BuildContext context) {
    if (question.type != MathQuestionType.judgement) {
      final selected = controller.selectedMathAnswer.value;
      if (selected.isEmpty) {
        return const SizedBox.shrink();
      }
      final good = selected == question.answer;
      return Padding(
        padding: const EdgeInsets.only(top: 13),
        child: _MathFeedbackContent(
          question: question,
          good: good,
          text: good ? '答对啦，可以进入下一题。' : '先记入错题本：${question.explanation}',
        ),
      );
    }

    final answer = controller.selectedJudgementAnswer.value;
    if (answer == null) {
      return const SizedBox.shrink();
    }
    final good = answer.toString() == question.answer;
    return Padding(
      padding: const EdgeInsets.only(top: 13),
      child: _MathFeedbackContent(
        question: question,
        good: good,
        text: good ? '判断正确，可以进入下一题。' : '这题已加入错题本：${question.explanation}',
      ),
    );
  }
}

class _MathFeedbackContent extends StatelessWidget {
  const _MathFeedbackContent({
    required this.question,
    required this.good,
    required this.text,
  });

  final MathQuestion question;
  final bool good;
  final String text;

  @override
  Widget build(BuildContext context) {
    final showAnswerImage =
        question.type == MathQuestionType.application &&
        question.answerImageSource.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FeedbackBox(good: good, text: text),
        if (showAnswerImage) ...[
          const SizedBox(height: 12),
          const Text(
            '图片答案',
            style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _AnswerImage(source: question.answerImageSource),
          ),
        ],
      ],
    );
  }
}

class _AnswerImage extends StatelessWidget {
  const _AnswerImage({required this.source});
  final String source;

  @override
  Widget build(BuildContext context) {
    Widget errorBuilder(BuildContext context, Object error, StackTrace? stack) {
      return Container(
        width: double.infinity,
        height: 130,
        color: AppColors.softBlue,
        alignment: Alignment.center,
        child: const Text('答案图片无法加载', style: TextStyle(color: AppColors.muted)),
      );
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        width: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: errorBuilder,
      );
    }
    return Image.file(
      File(source),
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: errorBuilder,
    );
  }
}

class ChinesePracticePanel extends GetView<PracticeController> {
  const ChinesePracticePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final question = controller.currentChineseQuestion;
      final submitted = controller.chineseSubmitted.value;
      final good = controller.chineseAnswer.value.trim() == question.answer;
      return PracticeCard(
        icon: Icons.edit_note_rounded,
        title: '语文填空',
        subtitle:
            '第 ${controller.chineseIndex.value + 1}/${controller.chineseQuestions.length} 题 · 诗词、词语搭配、课文背诵',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuestionBadge(text: question.typeLabel),
            const SizedBox(height: 12),
            if (question.passage.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  question.passage,
                  style: const TextStyle(height: 1.6, color: AppColors.ink),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              question.stem,
              style: const TextStyle(
                fontSize: 20,
                height: 1.4,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            if (question.type == ChineseQuestionType.choice)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: question.options
                    .map(
                      (option) => ChoiceChip(
                        label: Text(option),
                        selected: controller.chineseAnswer.value == option,
                        onSelected: submitted
                            ? null
                            : (_) => controller.chineseAnswer.value = option,
                      ),
                    )
                    .toList(),
              )
            else
              TextField(
                key: ValueKey('chinese-${controller.chineseIndex.value}'),
                onChanged: controller.chineseAnswer.call,
                enabled: !submitted,
                maxLines: question.type == ChineseQuestionType.reading ? 3 : 1,
                decoration: InputDecoration(
                  hintText: question.type == ChineseQuestionType.reading
                      ? '输入阅读题答案'
                      : '填写缺失词语',
                  filled: true,
                  fillColor: const Color(0xFFF7FAFD),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: submitted
                  ? (controller.hasNextChinese ? '下一题' : '再练一组')
                  : '提交答案',
              icon: submitted
                  ? Icons.arrow_forward_rounded
                  : Icons.send_rounded,
              onTap: submitted
                  ? controller.nextChineseQuestion
                  : controller.submitChinese,
            ),
            if (submitted) ...[
              const SizedBox(height: 13),
              FeedbackBox(
                good: good,
                text: good
                    ? '回答正确，点击下一题继续。'
                    : '正确答案是“${question.answer}”。${question.explanation}',
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.good,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool good;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = good ? AppColors.green : AppColors.coral;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 48,
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? activeColor : AppColors.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : AppColors.ink),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EnglishPracticePanel extends GetView<PracticeController> {
  const EnglishPracticePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sentence = controller.currentEnglishSentence;
      return PracticeCard(
        icon: Icons.record_voice_over_rounded,
        title: '英语跟读',
        subtitle:
            '第 ${controller.englishIndex.value + 1}/${controller.englishSentences.length} 句 · 听原音、录跟读、AI 评分',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuestionBadge(text: sentence.unit),
            const SizedBox(height: 11),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF7FF),
                borderRadius: BorderRadius.circular(21),
              ),
              child: Text(
                sentence.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  height: 1.3,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                RoundAction(
                  icon: Icons.volume_up_rounded,
                  label: '原音',
                  onTap: controller.playOriginalAudio,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: controller.toggleRecording,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 54,
                      decoration: BoxDecoration(
                        color: controller.recording.value
                            ? AppColors.deepBlue
                            : AppColors.blue,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x332DB6E8),
                            blurRadius: 18,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            controller.recording.value
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.recording.value ? '正在录音...' : '点击跟读',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            VoiceWave(active: controller.recording.value),
            if (controller.englishAttempted.value) ...[
              const SizedBox(height: 16),
              ScorePanel(score: controller.englishScore.value),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  WordChip(text: 'I', good: true),
                  WordChip(text: 'would', good: false),
                  WordChip(text: 'like', good: true),
                  WordChip(text: 'a glass', good: true),
                  WordChip(text: 'of water', good: false),
                ],
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: controller.hasNextEnglish ? '下一句' : '再练一组',
                icon: Icons.arrow_forward_rounded,
                onTap: controller.nextEnglishSentence,
              ),
            ],
          ],
        ),
      );
    });
  }
}
