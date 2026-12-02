class GuideInitModelData {
  final String backImageName;
  final String iconImageName;
  final String videoSourceName;

  GuideInitModelData({
    required this.backImageName,
    required this.iconImageName,
    required this.videoSourceName,
  });


  factory GuideInitModelData.fromJson(Map<String, dynamic> json) {
    return GuideInitModelData(
      backImageName: json['backImageName'],
      iconImageName: json['iconImageName'],
      videoSourceName: json['videoSourceName'],

    );
  }

  static List<GuideInitModelData> getGuideInitModelDataList() {
    return [
      GuideInitModelData(
        backImageName: 'assets/entry/g_back_0.png',
        iconImageName: 'assets/entry/g_icon_0.png',
        videoSourceName: 'assets/control/a_0.mp4',
      ),
      GuideInitModelData(
        backImageName: 'assets/entry/g_back_1.png',
        iconImageName: 'assets/entry/g_icon_1.png',
        videoSourceName: 'assets/control/a_1.mp4',
      ),
      GuideInitModelData(
        backImageName: 'assets/entry/g_back_2.png',
        iconImageName: 'assets/entry/g_icon_2.png',
        videoSourceName: 'assets/control/a_2.mp4',
      ),
    ];
  }
}
