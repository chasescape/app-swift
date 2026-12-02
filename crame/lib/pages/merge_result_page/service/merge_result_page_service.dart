import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/merge_result_page/controller/merge_result_page_controller.dart';
import 'package:ttfluttersdk/pages/merge_result_page/model/water_mask_model.dart';
import 'package:ttfluttersdk/pages/module_detail/controller/module_detail_controller.dart';
import 'package:ttfluttersdk/pages/module_detail/model/module_template_detail_model.dart';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_info.dart';

class MergeResultPageService {
  final controller = Get.find<MergeResultPageController>(); // ← 取控制器

  getTemplateDetail({String categoryId = "1", templateId}) async {
    Map<String, dynamic> params = {
      "data": {'categoryId': categoryId, "mainId": templateId},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.templteDetail, params);

    final recordData = moduleDetailRecordFromJson(re1.backData);

    return recordData;
  }

  getWaterMask() async {
    Map<String, dynamic> params = {"data": null};
    final re1 = await BridgeTool().postRequest(AppiUrl.wm, params);

    WmModel recordData = WmModel.fromJson(jsonDecode(re1.backData));

    return recordData;
  }

  /// 去合成
  toMergeResult(
    dynamic photoObj,
    ItemList template,
    bool isVideo,
    ModuleMergeType moduleMergeType,
  ) async {
    Map<String, dynamic> params = {};
    if (photoObj is UserPhotoRecordInfo &&
        moduleMergeType == ModuleMergeType.normal) {
      var photoMd5 = photoObj.photoMd5;
      var photoUrl = photoObj.sourceUrl;
      if (!isVideo) {
        params = {
          "data": {
            "userImgMd5": photoMd5,
            "sourceType": 'ImageFaceSwap',
            "trans": [
              {
                "faceIndexList": [0],
                "templateId": template.templateId,
                "userPic": [photoUrl],
              },
            ],
          },
        };
      } else {
        params = {
          "data": {
            "userImgMd5": photoMd5,
            "sourceType": 'videoSwapFace',
            "templateId": template.templateId,
            "userImgUrl": photoUrl,
          },
        };
      }
    } else if (photoObj is List<UserPhotoRecordInfo> &&
        moduleMergeType == ModuleMergeType.tengXunYun) {
      var style = jsonDecode(
        template.extJson ?? '',
      )['txVideoEffects']['templateStyle'];
      params = {
        "data": {
          "enhance": "", // 增强提示词
          "imgUrls": photoObj.map((item) => item.sourceUrl).toList(),
          "sourceType": "TX_VIDEO_EFFECTS",
          "style": style,
          "templateId": template.templateId,
          "userImgMd5": photoObj
              .map((item) => item.photoMd5)
              .toList()
              .join(','),
        },
      };
    } else if (photoObj is List<UserPhotoRecordInfo> &&
        moduleMergeType == ModuleMergeType.huoShan) {
      final extJson = template.extJson ?? '';
      print("extJson-1: $extJson");

      final extJsonData = jsonDecode(extJson);
      final imgCreate = extJsonData['imgCreate'];
      final enhance = imgCreate?['enhance'];

      List<String> templateList = [];
      final rawList = imgCreate?['templateList'];
      if (rawList is List) {
        templateList = rawList.whereType<String>().toList();
      }

      var photoUrls = photoObj
          .map((item) => item.sourceUrl)
          .whereType<String>()
          .toList();
      if (templateList.isNotEmpty) {
        photoUrls = [...templateList, ...photoUrls];
      }

      params = {
        "data": {
          "enhance": enhance,
          "imgUrls": photoUrls,
          "sourceType": 'HS_IMAGE_CREATE',
          "templateId": template.templateId,
          "userImgMd5": photoObj
              .map((item) => item.photoMd5)
              .toList()
              .join(','),
        },
      };
    }

    var withPath = photoObj is List<UserPhotoRecordInfo>
        ? AppiUrl.MLMultipleMerge
        : isVideo
        ? AppiUrl.MLMergeByVideo
        : AppiUrl.MLMergeByPic;
    if (moduleMergeType == ModuleMergeType.huoShan) {
      withPath = AppiUrl.tck;
    }
   
    try {
      final re1 = await BridgeTool().postRequest(
        withPath,
        params,
      );
      var data = jsonDecode(re1.backData.toString());
      print("合成结果：${jsonDecode(re1.backData.toString())}-${data['requestId']}");

      // 拿到合成结果--结果链接
      final res = await MergeResultPageService().mergeObs(
        data['requestId'],
        isVideo,
      );
      print(res);
      return res;
    } catch (e) {
      print("生成失败");
    } finally {
      EasyLoading.dismiss();
    }
  }

  /// 获取合成结果
  requestMergeResult(String requestId, bool isVideo) async {
    Map<String, dynamic> params = {
      "data": {
        'requestId': requestId,
        "sourceType": isVideo ? 'videoSwapFace' : 'ImageFaceSwap',
      },
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.mergeResult, params);
    print("合成结果：${re1.backData.toString()}");
    final map = jsonDecode(re1.backData);

    return map;
  }

  /// 监听合成结果
  Future<String> mergeObs(String requestId, bool isVideo) async {
    Completer<String> completer = Completer<String>();
    // ignore: unused_local_variable
    Timer? timer;
    int requestCount = 0; // 添加请求计数器
    const int maxRequestCount = 30; // 最大请求次数

    timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      // 增加请求计数
      requestCount++;

      // 检查是否超过最大请求次数
      if (requestCount > maxRequestCount) {
        print("合成结果查询超时，已查询 $requestCount 次，停止查询");
        timer.cancel();
        if (!completer.isCompleted) {
          completer.complete(''); // 返回空字符串表示超时
        }
        return;
      }

      requestMergeResult(requestId, isVideo)
          .then((value) {
            try {
              print("合成结果: ${value}");
              if (value != null && value != null) {
                if (value['status'] == 3) {
                  EasyLoading.showError("合成失败！");

                  /// 合成失败
                  timer.cancel();
                  completer.complete('');
                }
                if (value['status'] == 2) {
                  /// 合成成功
                  timer.cancel();
                  completer.complete(value['picComps'][0]['url']);
                }
                controller.waitTime.value =
                    value['queueStatus']['waitTime'] ?? 0;
              }
            } catch (e) {
              print("解析合成结果出错: $e");
            }
          })
          .catchError((error) {
            // 处理网络请求错误
            if (error is DioException &&
                error.type == DioExceptionType.cancel) {
              print("合成结果取消");
              timer.cancel();
              completer.complete('');
            }
          });
    });
    return completer.future;
  }
}
