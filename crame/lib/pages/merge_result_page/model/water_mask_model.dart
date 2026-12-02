class WmModel {
  final bool open;
  final String wmUrl;

  WmModel({required this.open, required this.wmUrl});

  factory WmModel.fromJson(Map<String, dynamic> json) => WmModel(
    open: json['open'] ?? false, // 默认值 false
    wmUrl: json['wmUrl'] ?? '', // 默认值空字符串
  );

  WmModel copyWith({bool? open, String? wmUrl}) =>
      WmModel(open: open ?? this.open, wmUrl: wmUrl ?? this.wmUrl);

  Map<String, dynamic> toJson() => {'open': open, 'wmUrl': wmUrl};

  @override
  String toString() {
    return 'WmModel(open: $open, wmUrl: $wmUrl)';
  }
}
