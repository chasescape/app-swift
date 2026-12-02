/*
排序	名称	"filterType
	滤镜类型"	"filterDegree
滤镜效果强度"
1	东京	4	70
2	水果	18	60
3	悸动	25	60
4	相片	21	60
5	沙滩	26	70
6	柠檬	36	70
7	旧调	70	70
8	罗马	63	70
9	哑灰	13	70
10	森林	48	70
11	冲浪	49	70
12	奶酪	77	70
13	胶片	75	70
14	黑白	17	60
15	白茶	1	60
16	冬日	20	60
*/

class FilterProcessModel {
  final int sort;
  final String name;
  final int filterType;
  final int filterDegree;
  /// 图片的名字
  String get imageName => 'assets/images/$filterType.webp';

  FilterProcessModel({required this.sort, required this.name, required this.filterType, required this.filterDegree});

  static List<FilterProcessModel> getFilterProcessList() {
    return [
      FilterProcessModel(sort: 1, name: '东京', filterType: 4, filterDegree: 70),
      FilterProcessModel(sort: 2, name: '水果', filterType: 18, filterDegree: 60),
      FilterProcessModel(sort: 3, name: '悸动', filterType: 25, filterDegree: 60),
      FilterProcessModel(sort: 4, name: '相片', filterType: 21, filterDegree: 60),
      FilterProcessModel(sort: 5, name: '沙滩', filterType: 26, filterDegree: 70),
      FilterProcessModel(sort: 6, name: '柠檬', filterType: 36, filterDegree: 70),
      FilterProcessModel(sort: 7, name: '旧调', filterType: 70, filterDegree: 70),
      FilterProcessModel(sort: 8, name: '罗马', filterType: 63, filterDegree: 70),
      FilterProcessModel(sort: 9, name: '哑灰', filterType: 13, filterDegree: 70),
      FilterProcessModel(sort: 10, name: '森林', filterType: 48, filterDegree: 70),
      FilterProcessModel(sort: 11, name: '冲浪', filterType: 49, filterDegree: 70),
      FilterProcessModel(sort: 12, name: '奶酪', filterType: 77, filterDegree: 70),
      FilterProcessModel(sort: 13, name: '胶片', filterType: 75, filterDegree: 70),
      FilterProcessModel(sort: 14, name: '黑白', filterType: 17, filterDegree: 60),
      FilterProcessModel(sort: 15, name: '白茶', filterType: 1, filterDegree: 60),
      FilterProcessModel(sort: 16, name: '冬日', filterType: 20, filterDegree: 60),
    ];
  }
}