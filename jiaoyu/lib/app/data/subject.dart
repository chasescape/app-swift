import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum Subject {
  chinese('语文', Icons.article_rounded, AppColors.coral),
  math('数学', Icons.calculate_rounded, AppColors.amber),
  english('英语', Icons.mic_rounded, AppColors.blue);

  const Subject(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
