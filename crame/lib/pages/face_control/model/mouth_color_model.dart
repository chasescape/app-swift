/*
排序	名称	色号
1	蜜桃粉	#F0A29E
2	冰沙乌龙	#E09297
3	草莓啵啵	#B32125
4	玫瑰茶	#E13B45
5	番茄	#E43A30
6	红丝绒	#6D090E
7	芭比粉	#E1547E
8	烟粉	#A54D52
9	火龙果	#B84159
10	电光蓝	#1D4FAF
11	魔女紫	#6E204A
12	大理石	#95848C
13	摩卡	#824E44
14	杏仁烤奶	#A16348
*/

class MouthColorModel {
  final int sort;
  final String name;
  final String color;
  String get imageName => 'assets/images/${sort}_s.jpg';
  MouthColorModel({required this.sort, required this.name, required this.color});

  static List<MouthColorModel> getMouthColorList() {
    return [
      MouthColorModel(sort: 1, name: '蜜桃粉', color: '#F0A29E'),
      MouthColorModel(sort: 2, name: '冰沙乌龙', color: '#E09297'),
      MouthColorModel(sort: 3, name: '草莓啵啵', color: '#B32125'),
      MouthColorModel(sort: 4, name: '玫瑰茶', color: '#E13B45'),
      MouthColorModel(sort: 5, name: '番茄', color: '#E43A30'),
      MouthColorModel(sort: 6, name: '红丝绒', color: '#6D090E'),
      MouthColorModel(sort: 7, name: '芭比粉', color: '#E1547E'),
      MouthColorModel(sort: 8, name: '烟粉', color: '#A54D52'),
      MouthColorModel(sort: 9, name: '火龙果', color: '#B84159'),
      MouthColorModel(sort: 10, name: '电光蓝', color: '#1D4FAF'),
      MouthColorModel(sort: 11, name: '魔女紫', color: '#6E204A'),
      MouthColorModel(sort: 12, name: '大理石', color: '#95848C'),
      MouthColorModel(sort: 13, name: '摩卡', color: '#824E44'),
      MouthColorModel(sort: 14, name: '杏仁烤奶', color: '#A16348'),
    ];
  }
}