import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 底部间距
double getBottomPadding() {
  final context = Get.context;
  if (context == null) {
    return 46.h;
  }

  final bottomPadding = MediaQuery.of(context).padding.bottom;

  if (bottomPadding == 0) {
    return 46.h + 20.h;
  }

  return bottomPadding + 33.h;
}

// String videoString =
//     'https://fasthuyitool.jidiandian.cn/web_static_assets/koi/WinningCheckrc-upload-1765788169153-2/guangyihecheng.mp4';

String test_face_url = '';

/// 是否过审
bool get mlIsReView =>
    BergallCoordination.overstretchPieceCarnality.playHunchScalenussyndrome;

// bool get mlIsReView => true;

/// 是否是vip
bool get mlIsVip => dragClaim().budgeComeshortLauderNapalm.value;
// bool get mlIsVip => true;

/// 截止日期
// String get mlDeadLine => dragClaim().genuflectIncommodiousness.value;

/// 订阅页需要传入的模板id 临时id
var mlTemplateID = '';
