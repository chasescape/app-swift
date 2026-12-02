import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class BottomWidget extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const BottomWidget({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      alignment: Alignment.center,
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: ColorExten.fromHex('#FF728E'),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: TextStyle(fontSize: 16.sp, color: Colors.white, fontWeight: FontWeight.w600)),
    ));
  }
}