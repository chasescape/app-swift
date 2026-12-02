import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

///HMAC-SHA1加密用的（这个是第三方库需要依赖）
import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:ttfluttersdk/util/aliyun_oss/oss_data_model.dart';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/blu_tool/blu_tool.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class OssHandle {
  Future<Uint8List?> compressFile(File file) async {
    // 读取图片文件
    final imageBytes = await file.readAsBytes();

    // 解码图片
    final image = img.decodeImage(Uint8List.fromList(imageBytes));
    if (image == null) {
      return null;
    }

    // 获取图片分辨率
    final width = image.width;
    final height = image.height;
    final radio = width / height;

    var newWidth = 0;
    var newHeight = 0;

    if (radio > 1) {
      newWidth = 1000;
      newHeight = (newWidth / radio).floor();
    } else {
      newHeight = 1000;
      newWidth = (newHeight * radio).floor();
    }

    var result = await FlutterImageCompress.compressWithFile(
      file.path,
      minWidth: newWidth,
      minHeight: newHeight,
      quality: 100,
      rotate: 0,
    );

    return result;
  }

  String getMd5(Uint8List data) {
    // 计算 MD5 哈希
    final digest = md5.convert(data);
    // 返回 MD5 字符串
    return digest.toString();
  }

  Future<OssSignInfoModel?> getSignInfoByFile(File file) async {
    if (file.path.isEmpty) {
      return null;
    }

    var fileTypeStr = "";
    if (file.path.endsWith(".mp4") ||
        file.path.endsWith(".MP4") ||
        file.path.endsWith(".mov")) {
      fileTypeStr = 'mp4';
    } else if (file.path.endsWith(".mpeg") || file.path.endsWith(".MPEG")) {
      fileTypeStr = 'mpeg';
    } else if (file.path.endsWith(".jpg") || file.path.endsWith(".JPG")) {
      fileTypeStr = 'jpg';
    } else if (file.path.endsWith(".jpeg") || file.path.endsWith(".JPEG")) {
      fileTypeStr = 'jpeg';
    } else if (file.path.endsWith(".PNG") || file.path.endsWith(".png")) {
      fileTypeStr = 'png';
    }

    return await getSignInfo(fileTypeStr);
  }

  Future<OssSignInfoModel?> getSignInfo(String fileTypeStr) async {
    final map1 = {"businessPath": "9", "fileTypeStr": fileTypeStr};

    final netModel = await BridgeTool().postRequest(AppiUrl.MLOssInfo, {
      "data": map1,
    });

    final map2 = jsonDecode(netModel.backData);
    final ossDataModel = OssSignInfoModel.fromJson(map2);

    return ossDataModel;
  }

  Future<String?> uploadToOSS(
    OssSignInfoModel infoModel,
    Uint8List fileData,
  ) async {
    if (infoModel.signUrl == null || infoModel.signUrl!.isEmpty) {
      return null;
    }

    BaseOptions options = BaseOptions();
    options.responseType = ResponseType.json;

    options.headers = {"Content-Type": infoModel.contentType};
    //创建dio对象
    Dio dio = Dio(options);

    CancelToken uploadCancelToken = CancelToken();

    final data = fileData;

    try {
      // 发送请求
      final response = await dio.put(
        infoModel.signUrl!,
        data: data,
        cancelToken: uploadCancelToken,
        onSendProgress: (int count, int data) {},
      );
      if (response.statusCode == 200) {
        debugPrint('文件上传成功${response.data}');
      }
      // 成功后返回文件访问路径
      return infoModel.sourceOssUrl;
    } catch (e) {
      print(e);
    }
    return null;
  }

  //检验图片
  Future<bool?> checkPhoto(String url) async {
    final netModel = await BridgeTool().postRequest(AppiUrl.MLPhotoCheck, {
      "data": {
        "userPic": [url],
      },
    });
    print("checkPhoto${netModel.backData}");
    if (netModel.backData is Map<String, dynamic>) {
      final success = netModel.backData['success'];
      if (success == true) {
        return true;
      } else {
        return false;
      }
    } else {}
    return null;
  }

  //检验图片
  Future<bool?> authPhoto(String url) async {
    final netModel = await BridgeTool().postRequest(AppiUrl.photoAuth, {
      "data": {
        "userPic": [url],
      },
    });
    var res = jsonDecode(netModel.backData);
    print("authPhoto$res");
    if (res is Map<String, dynamic>) {
      final success = res['success'];
      if (success == true) {
        BluTool.track('app_activity', {
          'activity_name': '素材详情页展示',
          'activity_state': '人脸校验成功',
        });
        return true;
      } else {
        BluTool.track('app_activity', {
          'activity_name': '素材详情页展示',
          'activity_state': '人脸校验失败',
        });
        // Fluttertoast.showToast(msg: netModel.data["message"],gravity: ToastGravity.CENTER);
        return false;
      }
    } else {
      BluTool.track('app_activity', {
        'activity_name': '素材详情页展示',
        'activity_state': '人脸校验失败',
      });
    }
    return null;
  }

  ///上传图片
  Future<NetFileModel?> uploadPhoto(File file) async {
    final imageData = await compressFile(file);
    final signModel = await getSignInfoByFile(file);

    if (imageData == null || signModel == null) return null;

    final resultUrl = await uploadToOSS(signModel, imageData);
    if (resultUrl == null) return null;
    debugPrint("上传的结果$resultUrl");
    // final resultUrl2 = await checkPhoto(resultUrl);

    final model = NetFileModel();
    model.sourceUrl = resultUrl;
    model.photoMd5 = getMd5(imageData);
    model.sourceFile = file;

    return model;
  }

  ///获取文件类型
  static String getFileType(String path) {
    print(path);
    List<String> array = path.split('.');
    return array[array.length - 1];
  }

  ///上传图片
  Future<String?> uploadUint8ListPhoto(
    Uint8List imageData, {
    double? resolutionW,
    double? resolutionH,
  }) async {
    // 解码图片
    final image = img.decodeImage(imageData);
    if (image == null) {
      return null;
    }

    // 获取图片分辨率
    final width = image.width;
    final height = image.height;
    final radio = width / height;

    var newWidth = 0;
    var newHeight = 0;

    if (radio > 1) {
      newWidth = 1000;
      newHeight = (newWidth / radio).floor();
    } else {
      newHeight = 1000;
      newWidth = (newHeight * radio).floor();
    }

    if (resolutionW != null) {
      newWidth = resolutionW.toInt();
    }
    if (resolutionH != null) {
      newHeight = resolutionH.toInt();
    }

    var expressResult = await FlutterImageCompress.compressWithList(
      imageData,
      minWidth: newWidth,
      minHeight: newHeight,
      quality: 100,
      rotate: 0,
    );

    if (resolutionW != null || resolutionH != null) {
      img.Image imagessss = img.decodeImage(expressResult)!;
      if (imagessss.width > newWidth || imagessss.height > newHeight) {
        img.Image resizedImage = img.copyResize(
          imagessss,
          width: newWidth,
          height: newHeight,
        );
        Uint8List compressedImage = img.encodePng(resizedImage);
        expressResult = compressedImage;
      }
    }

    // final result = await ImageGallerySaver.saveImage(compressedImage);
    // TestDialog().show(compressedImage);

    var signModel = await getSignInfo('png');
    if (signModel == null) return null;
    return await uploadToOSS(signModel, expressResult);
  }

  ///上传视频
  Future<NetFileModel?> uploadVideo(File file) async {
    final signModel = await getSignInfoByFile(file);

    if (signModel == null) return null;

    final imageData = await file.readAsBytes();

    final resultUrl = await uploadToOSS(signModel, imageData);
    if (resultUrl == null) return null;

    final model = NetFileModel();
    model.sourceUrl = resultUrl;

    return model;
  }
}
