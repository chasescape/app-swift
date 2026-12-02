/*
名称	eyeEnlarging	faceLifting	smoothing	whitening
清透氧气	10	30	20	70
淡颜减龄	40	30	50	70
元气少女	50	50	20	70
奶油肌	20	10	50	70
高透无暇	30	10	70	70
*/

class FaceBeauModel {
  final String name;
  final int eyeEnlarging;
  final int faceLifting;
  final int smoothing;
  final int whitening;
  final int sort;

  String get bluValue => 'eyeEnlarging:${eyeEnlarging}_faceLifting:${faceLifting}_smoothing:${smoothing}_whitening:${whitening}';
  String get imageName => 'assets/images/${sort}_k.JPG';

  @override
  String toString() {
    return '----->模型FaceBeauModel(name: $name, eyeEnlarging: $eyeEnlarging, faceLifting: $faceLifting, smoothing: $smoothing, whitening: $whitening, sort: $sort)';
  }


  FaceBeauModel({required this.sort,    
    required this.name,
    required this.eyeEnlarging,
    required this.faceLifting,
    required this.smoothing, required this.whitening,
  });

  static List<FaceBeauModel> getFaceBeauList() {
    return [
      FaceBeauModel(
        sort: 1,
        name: '清透氧气',
        eyeEnlarging: 10,
        faceLifting: 30,
        smoothing: 20,
        whitening: 70,
      ),
      FaceBeauModel(
        sort: 2,
        name: '淡颜减龄',
        eyeEnlarging: 40,
        faceLifting: 30,
        smoothing: 50,
        whitening: 70,
      ),
      FaceBeauModel(
        sort: 3,
        name: '元气少女',
        eyeEnlarging: 50,
        faceLifting: 50,
        smoothing: 20,
        whitening: 70,
      ),
      FaceBeauModel(
        sort: 4,
        name: '奶油肌',
        eyeEnlarging: 20,
        faceLifting: 10,
        smoothing: 50,
        whitening: 70,
      ),
      FaceBeauModel(
        sort: 5,
        name: '高透无暇',
        eyeEnlarging: 30,
        faceLifting: 10,
        smoothing: 70,
        whitening: 70,
      ),
    ];
  }
}
