import 'subject.dart';

enum MathQuestionType {
  choice('选择题'),
  judgement('判断题'),
  calculation('计算题'),
  application('应用题');

  const MathQuestionType(this.label);
  final String label;
}

enum ChineseQuestionType {
  fillBlank('填空题'),
  choice('选择题'),
  reading('阅读理解');

  const ChineseQuestionType(this.label);
  final String label;
}

sealed class QuestionItem {
  const QuestionItem({
    required this.id,
    required this.subject,
    required this.title,
    required this.answer,
    required this.explanation,
    required this.createdAt,
    this.isDemo = false,
  });

  final String id;
  final Subject subject;
  final String title;
  final String answer;
  final String explanation;
  final DateTime createdAt;
  final bool isDemo;

  String get typeLabel;
  String get subtitle;
}

class MathQuestion extends QuestionItem {
  const MathQuestion({
    required super.id,
    required super.title,
    required this.type,
    required super.answer,
    required super.explanation,
    required super.createdAt,
    super.isDemo,
    this.options = const [],
    this.answerImageSource = '',
  }) : super(subject: Subject.math);

  final MathQuestionType type;
  final List<String> options;
  final String answerImageSource;

  @override
  String get typeLabel => type.label;

  @override
  String get subtitle => options.isEmpty ? answer : options.join(' / ');
}

class ChineseQuestion extends QuestionItem {
  const ChineseQuestion({
    required super.id,
    required String stem,
    required this.type,
    required super.answer,
    required super.explanation,
    required super.createdAt,
    super.isDemo,
    this.options = const [],
    this.passage = '',
  }) : super(subject: Subject.chinese, title: stem);

  String get stem => title;
  final ChineseQuestionType type;
  final List<String> options;
  final String passage;

  @override
  String get typeLabel => type.label;

  @override
  String get subtitle => passage.isNotEmpty ? passage : answer;
}

class EnglishSentence extends QuestionItem {
  const EnglishSentence({
    required super.id,
    required String text,
    required this.unit,
    required String tip,
    String? answer,
    required super.createdAt,
    super.isDemo,
    this.audioSource = '',
  }) : super(
         subject: Subject.english,
         title: text,
         answer: answer ?? text,
         explanation: tip,
       );

  String get text => title;
  String get tip => explanation;
  final String unit;
  final String audioSource;

  @override
  String get typeLabel => '听说跟读';

  @override
  String get subtitle => unit;
}
