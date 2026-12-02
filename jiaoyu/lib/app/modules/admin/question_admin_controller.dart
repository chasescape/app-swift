import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/question_repository.dart';
import '../../data/question.dart';
import '../../data/subject.dart';

class QuestionAdminController extends GetxController {
  final repository = Get.find<QuestionRepository>();

  final selectedFilter = Rxn<Subject>();
  final editingId = RxnString();
  final formSubject = Subject.math.obs;
  final mathType = MathQuestionType.choice.obs;
  final chineseType = ChineseQuestionType.fillBlank.obs;
  final title = TextEditingController();
  final optionsText = TextEditingController();
  final answer = TextEditingController();
  final explanation = TextEditingController();
  final unit = TextEditingController();
  final passage = TextEditingController();
  final audioSource = TextEditingController();
  final mathAnswerImage = TextEditingController();

  List<QuestionItem> get filteredQuestions {
    final filter = selectedFilter.value;
    final items = filter == null
        ? repository.questions.toList()
        : repository.bySubject(filter);
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  int countFor(Subject subject) => repository.bySubject(subject).length;

  void selectFilter(Subject? subject) => selectedFilter.value = subject;

  void beginAdd([Subject subject = Subject.math]) {
    editingId.value = null;
    formSubject.value = subject;
    mathType.value = MathQuestionType.choice;
    chineseType.value = ChineseQuestionType.fillBlank;
    title.clear();
    optionsText.clear();
    answer.clear();
    explanation.clear();
    unit.clear();
    passage.clear();
    audioSource.clear();
    mathAnswerImage.clear();
  }

  void beginEdit(QuestionItem item) {
    editingId.value = item.id;
    formSubject.value = item.subject;
    title.text = item.title;
    answer.text = item.answer;
    explanation.text = item.explanation;
    optionsText.clear();
    passage.clear();
    unit.clear();
    audioSource.clear();
    mathAnswerImage.clear();
    switch (item) {
      case MathQuestion():
        mathType.value = item.type;
        optionsText.text = item.options.join('\n');
        mathAnswerImage.text = item.answerImageSource;
      case ChineseQuestion():
        chineseType.value = item.type;
        optionsText.text = item.options.join('\n');
        passage.text = item.passage;
      case EnglishSentence():
        unit.text = item.unit;
        audioSource.text = item.audioSource;
    }
  }

  Future<void> pickAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path != null) audioSource.text = path;
  }

  Future<void> pickMathAnswerImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path != null) mathAnswerImage.text = path;
  }

  bool save() {
    final questionText = title.text.trim();
    final correctAnswer = answer.text.trim();
    if (questionText.isEmpty || correctAnswer.isEmpty) {
      Get.snackbar('还不能保存', '请填写题目内容和正确答案。');
      return false;
    }

    final options = optionsText.text
        .split(RegExp(r'[\n,，;；]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    if ((formSubject.value == Subject.math &&
                mathType.value == MathQuestionType.choice ||
            formSubject.value == Subject.chinese &&
                chineseType.value == ChineseQuestionType.choice) &&
        options.length < 2) {
      Get.snackbar('选项不足', '选择题至少需要填写 2 个选项，每行一个。');
      return false;
    }

    final oldItem = editingId.value == null
        ? null
        : repository.questions.firstWhereOrNull(
            (item) => item.id == editingId.value,
          );
    final id =
        editingId.value ?? DateTime.now().microsecondsSinceEpoch.toString();
    final createdAt = oldItem?.createdAt ?? DateTime.now();
    final item = switch (formSubject.value) {
      Subject.math => MathQuestion(
        id: id,
        title: questionText,
        type: mathType.value,
        options: mathType.value == MathQuestionType.choice ? options : const [],
        answer: mathType.value == MathQuestionType.judgement
            ? (correctAnswer == '正确'
                  ? 'true'
                  : correctAnswer == '错误'
                  ? 'false'
                  : correctAnswer)
            : correctAnswer,
        explanation: explanation.text.trim(),
        answerImageSource: mathAnswerImage.text.trim(),
        createdAt: createdAt,
        isDemo: oldItem?.isDemo ?? false,
      ),
      Subject.chinese => ChineseQuestion(
        id: id,
        stem: questionText,
        type: chineseType.value,
        options: chineseType.value == ChineseQuestionType.choice
            ? options
            : const [],
        passage: passage.text.trim(),
        answer: correctAnswer,
        explanation: explanation.text.trim(),
        createdAt: createdAt,
        isDemo: oldItem?.isDemo ?? false,
      ),
      Subject.english => EnglishSentence(
        id: id,
        text: questionText,
        unit: unit.text.trim().isEmpty ? '自定义课程' : unit.text.trim(),
        tip: explanation.text.trim(),
        answer: correctAnswer,
        audioSource: audioSource.text.trim(),
        createdAt: createdAt,
        isDemo: oldItem?.isDemo ?? false,
      ),
    };
    repository.save(item);
    return true;
  }

  bool delete(QuestionItem item) {
    if (item.isDemo) {
      Get.snackbar('已保留测试数据', '测试题可以编辑，但不能删除。');
      return false;
    }
    repository.delete(item.id);
    return true;
  }

  @override
  void onClose() {
    title.dispose();
    optionsText.dispose();
    answer.dispose();
    explanation.dispose();
    unit.dispose();
    passage.dispose();
    audioSource.dispose();
    mathAnswerImage.dispose();
    super.onClose();
  }
}
