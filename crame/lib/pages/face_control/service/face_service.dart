import 'dart:convert';

import 'package:ttfluttersdk/pages/face_control/model/beatuty_enum.dart';
import 'package:ttfluttersdk/pages/face_control/model/face_beau_model.dart';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class FaceService {
  Future<String> filterResult({
    String url = '',
    int filterType = 57,
    int filterDegree = 80,
  }) async {
    /*
          "filterDegree": 80,
    "filterType": 0,
    "url": ""
      */
    Map<String, dynamic> params = {
      "data": {
        'filterDegree': filterDegree,
        'filterType': filterType,
        'url': url,
      },
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.filter_result, params);
    print('------');
    print(re1.backData);

    final re = jsonDecode(re1.backData);
    print('222--> : ${re['url']}');

    final resultUrl = re['url'] ?? '';
    print(re);

    return resultUrl;
  }

  Future<String> faceBeauty({
    String url = '',
    BeatutyEnum enumType = BeatutyEnum.white,
    int value = 0,
  }) async {
    var typeString = '';
    switch (enumType) {
      case BeatutyEnum.bigEye:
        typeString = 'eyeEnlarging';
        break;
      case BeatutyEnum.slimFace:
        typeString = 'faceLifting';
        break;
      case BeatutyEnum.skinSmooth:
        typeString = 'smoothing';
        break;
      case BeatutyEnum.white:
        typeString = 'whitening';
        break;
    }

   var innerParams = {
    'eyeEnlarging' : 0,
    'faceLifting' : 0,
    'smoothing' : 0,
    'whitening' : 0,
   };

   innerParams[typeString] = value;

    Map<String, dynamic> params = {
      "data": {'url': url, ...innerParams},
    };

    print('beauty params: $params');
    final re1 = await BridgeTool().postRequest(AppiUrl.faceBeauty, params);
    print('beanutt********');
    print(re1.backData);

    final re = jsonDecode(re1.backData);
    print('beauty result: ${re['url']}');

    final resultUrl = re['url'] ?? '';
    print(re);

    return resultUrl;
  }

  Future<String> completeFaceBeauty(String url, FaceBeauModel model) async {
    Map<String, dynamic> params = {
      "data": {
        'url': url,
        'eyeEnlarging': model.eyeEnlarging,
        'faceLifting': model.faceLifting,
        'smoothing': model.smoothing,
        'whitening': model.whitening,
      },
    };

    print('beauty params: $params');
    final re1 = await BridgeTool().postRequest(AppiUrl.faceBeauty, params);
    print('beanutt********');
    print(re1.backData);

    final re = jsonDecode(re1.backData);
    print('beauty result: ${re['url']}');

    final resultUrl = re['url'] ?? '';
    print(re);

    return resultUrl;
  }

  Future<String> facePlay({
    String url = '',
    int r = 0,
    int g = 0,
    int b = 0,
  }) async {
    Map<String, dynamic> params = {
      "data": {
        'url': url,
        "rgbaInfo": {"r": r, "g": g, "b": b, "a": 50},
      },
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.facePlay, params);
    print('facePlay result: ${re1.backData}');
    final re = jsonDecode(re1.backData);
    final resultUrl = re['url'] ?? '';
    print('facePlay result: $resultUrl');

    return resultUrl;
  }
}
