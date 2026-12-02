import 'package:get/get.dart';

import '../data/question.dart';
import '../data/subject.dart';

class QuestionRepository extends GetxController {
  final questions = <QuestionItem>[..._demoQuestions].obs;

  List<MathQuestion> get mathQuestions =>
      questions.whereType<MathQuestion>().toList();
  List<ChineseQuestion> get chineseQuestions =>
      questions.whereType<ChineseQuestion>().toList();
  List<EnglishSentence> get englishSentences =>
      questions.whereType<EnglishSentence>().toList();

  List<QuestionItem> bySubject(Subject subject) =>
      questions.where((item) => item.subject == subject).toList();

  void save(QuestionItem item) {
    final index = questions.indexWhere((question) => question.id == item.id);
    if (index == -1) {
      questions.insert(0, item);
    } else {
      questions[index] = item;
    }
  }

  void delete(String id) {
    questions.removeWhere((item) => item.id == id);
  }

  static final _demoQuestions = <QuestionItem>[
    MathQuestion(
      id: 'demo-math-1',
      title: '6 x 4 = ?',
      type: MathQuestionType.choice,
      options: ['18', '20', '24', '28'],
      answer: '24',
      explanation: '6 个 4 相加等于 24。',
      createdAt: DateTime(2026, 10, 1),
      isDemo: true,
    ),
    MathQuestion(
      id: 'demo-math-2',
      title: '0 是偶数，对吗？',
      type: MathQuestionType.judgement,
      answer: 'true',
      explanation: '整数中能被 2 整除的数是偶数，0 也能被 2 整除。',
      createdAt: DateTime(2026, 10, 2),
      isDemo: true,
    ),
    MathQuestion(
      id: 'demo-math-3',
      title: '15 + 8 = ?',
      type: MathQuestionType.choice,
      options: ['21', '22', '23', '24'],
      answer: '23',
      explanation: '15 先加 5 得 20，再加 3 得 23。',
      createdAt: DateTime(2026, 10, 3),
      isDemo: true,
    ),
    ChineseQuestion(
      id: 'demo-chinese-1',
      stem: '床前 ____ 光，疑是地上霜。',
      type: ChineseQuestionType.fillBlank,
      answer: '明月',
      explanation: '出自李白《静夜思》，“床前明月光”。',
      createdAt: DateTime(2026, 10, 4),
      isDemo: true,
    ),
    ChineseQuestion(
      id: 'demo-chinese-2',
      stem: '春眠不觉晓，处处闻____。',
      type: ChineseQuestionType.fillBlank,
      answer: '啼鸟',
      explanation: '出自孟浩然《春晓》，“处处闻啼鸟”。',
      createdAt: DateTime(2026, 10, 5),
      isDemo: true,
    ),
    ChineseQuestion(
      id: 'demo-chinese-3',
      stem: '小荷才露尖尖角，早有____立上头。',
      type: ChineseQuestionType.fillBlank,
      answer: '蜻蜓',
      explanation: '出自杨万里《小池》，“早有蜻蜓立上头”。',
      createdAt: DateTime(2026, 10, 6),
      isDemo: true,
    ),
    EnglishSentence(
      id: 'demo-english-1',
      text: 'I would like a glass of water.',
      unit: 'Unit 2 · Daily English',
      tip: '注意 would like 连读，water 的尾音更轻。',
      createdAt: DateTime(2026, 10, 7),
      isDemo: true,
    ),
    EnglishSentence(
      id: 'demo-english-2',
      text: 'The little star is shining.',
      unit: 'Unit 3 · Phonics',
      tip: 'little 的 /t/ 要轻，shining 第一音节重读。',
      createdAt: DateTime(2026, 10, 8),
      isDemo: true,
    ),
    EnglishSentence(
      id: 'demo-english-3',
      text: 'Can you help me with my homework?',
      unit: 'Unit 4 · Classroom',
      tip: 'Can you 可以连读，homework 不要漏掉 /w/。',
      createdAt: DateTime(2026, 10, 9),
      isDemo: true,
    ),
  ];
}
