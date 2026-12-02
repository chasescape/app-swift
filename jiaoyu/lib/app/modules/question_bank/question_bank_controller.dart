import 'package:get/get.dart';

class QuestionBankController extends GetxController {
  final selectedCategory = '全部'.obs;
  final searchExpanded = false.obs;
  final searchKeyword = ''.obs;

  final categories = const ['全部', '选择题', '判断题', '计算', '应用题', '易错题'];

  final banks = const [
    QuestionBankItem(
      title: '乘法口诀专项',
      subtitle: '6-9 的乘法口诀，适合课前热身',
      category: '选择题',
      difficulty: '基础',
      questionCount: 12,
      progress: .62,
    ),
    QuestionBankItem(
      title: '奇数偶数判断',
      subtitle: '判断数字性质，训练概念准确度',
      category: '判断题',
      difficulty: '基础',
      questionCount: 8,
      progress: .35,
    ),
    QuestionBankItem(
      title: '两位数加减法',
      subtitle: '进位、退位、口算速度综合训练',
      category: '计算',
      difficulty: '提升',
      questionCount: 16,
      progress: .48,
    ),
    QuestionBankItem(
      title: '购物应用题',
      subtitle: '把生活场景转成数学表达式',
      category: '应用题',
      difficulty: '挑战',
      questionCount: 10,
      progress: .2,
    ),
    QuestionBankItem(
      title: '本周易错复练',
      subtitle: '系统自动整理最近答错的数学题',
      category: '易错题',
      difficulty: '复习',
      questionCount: 6,
      progress: .78,
    ),
  ];

  List<QuestionBankItem> get filteredBanks {
    final category = selectedCategory.value;
    final keyword = searchKeyword.value.trim().toLowerCase();
    return banks.where((item) {
      final matchCategory = category == '全部' || item.category == category;
      final matchKeyword =
          keyword.isEmpty ||
          item.title.toLowerCase().contains(keyword) ||
          item.subtitle.toLowerCase().contains(keyword) ||
          item.category.toLowerCase().contains(keyword) ||
          item.difficulty.toLowerCase().contains(keyword);
      return matchCategory && matchKeyword;
    }).toList();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void toggleSearch() {
    searchExpanded.toggle();
    if (!searchExpanded.value) {
      searchKeyword.value = '';
    }
  }

  void updateSearch(String value) {
    searchKeyword.value = value;
  }

  void clearSearch() {
    searchKeyword.value = '';
  }
}

class QuestionBankItem {
  const QuestionBankItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.progress,
  });

  final String title;
  final String subtitle;
  final String category;
  final String difficulty;
  final int questionCount;
  final double progress;
}
