class WrongQuestion {
  const WrongQuestion({
    required this.subject,
    required this.title,
    required this.detail,
    required this.answer,
    required this.tag,
    this.mastered = false,
  });

  final String subject;
  final String title;
  final String detail;
  final String answer;
  final String tag;
  final bool mastered;

  WrongQuestion copyWith({bool? mastered}) {
    return WrongQuestion(
      subject: subject,
      title: title,
      detail: detail,
      answer: answer,
      tag: tag,
      mastered: mastered ?? this.mastered,
    );
  }
}
