import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class BoProtocolWidget extends StatelessWidget {
  final bool isChecked;
  final VoidCallback onChecked;

  final VoidCallback onServiceProtocol;
  final VoidCallback onAutoRenewalProtocol;

  final bool isSubModel; // 是否是订阅模式
  const BoProtocolWidget({
    super.key,
    this.isChecked = false,
    required this.onChecked,
    required this.onServiceProtocol,
    required this.onAutoRenewalProtocol,
    required this.isSubModel,
  });

  @override
  Widget build(BuildContext context) {
    final checkedimageName = isSubModel ? 'assets/entry/g_se_0.png' : 'assets/entry/g_se_1.png';
    return Container(
      alignment: Alignment.topCenter,
      color: Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          GestureDetector(
            onTap: onChecked,
            child: Image.asset(
              isChecked
                  ? checkedimageName
                  : 'assets/entry/g_check_0.png',
              width: 20.w,
              height: 20.w,
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            '开通会员代表接受',
            style: TextStyle(
              fontSize: 11.sp,
              color: ColorExten.fromHex('#220B0F').withOpacity(0.4),
            ),
          ),

          GestureDetector(
            onTap: onServiceProtocol,
            child: Text(
              '《会员服务协议》',
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
              ),
            ),
          ),

          Text(
            '与',
            style: TextStyle(
              fontSize: 11.sp,
              color: ColorExten.fromHex('#220B0F').withOpacity(0.4),
            ),
          ),

          GestureDetector(
            onTap: onAutoRenewalProtocol,
            child: Text(
              '《自动续费协议》',
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorExten.fromHex('#220B0F').withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
