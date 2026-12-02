// 16进制颜色
import 'package:flutter/material.dart';

extension ColorExten on Color {
  static Color fromHex(String hexString) => Color(int.parse(hexString.replaceAll('#', '0xFF')));
}

