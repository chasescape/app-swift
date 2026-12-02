import 'package:get/get.dart';

import '../data/wrong_question.dart';

class WrongBookController extends GetxController {
  final selectedStatus = WrongQuestionStatus.reviewing.obs;

  final items = <WrongQuestion>[
    const WrongQuestion(
      subject: '数学',
      title: '分数比较',
      detail: '3/8 和 1/2 哪个更大？',
      answer: '1/2 更大',
      tag: '选择题',
    ),
    const WrongQuestion(
      subject: '英语',
      title: '跟读发音',
      detail: 'The little star is shining.',
      answer: '注意 little 的 /t/ 和 shining 的重音。',
      tag: '跟读',
      mastered: true,
    ),
  ].obs;

  List<WrongQuestion> get reviewingItems =>
      items.where((item) => !item.mastered).toList();

  List<WrongQuestion> get masteredItems =>
      items.where((item) => item.mastered).toList();

  List<WrongQuestion> get filteredItems {
    return selectedStatus.value == WrongQuestionStatus.reviewing
        ? reviewingItems
        : masteredItems;
  }

  int get reviewingCount => reviewingItems.length;
  int get masteredCount => masteredItems.length;

  void add(WrongQuestion item) {
    if (items.any((old) => old.detail == item.detail)) return;
    items.insert(0, item);
  }

  void selectStatus(WrongQuestionStatus status) {
    selectedStatus.value = status;
  }

  void setMastered(WrongQuestion item, bool mastered) {
    final index = items.indexWhere((old) => old.detail == item.detail);
    if (index == -1) return;
    items[index] = items[index].copyWith(mastered: mastered);
  }
}

enum WrongQuestionStatus { reviewing, mastered }
