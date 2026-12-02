import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/util/aliyun_oss/oss_data_model.dart';
import 'package:ttfluttersdk/util/aliyun_oss/oss_handle.dart';
import 'package:ttfluttersdk/util/database/user_photo_record/user_photo_record_manager.dart';
import 'package:ttfluttersdk/util/native/image_preview_dialog.dart';

/// 图片选择工具类
/// 用于Flutter与iOS原生交互，选择相册图片
class ImagePickerUtil {
  ImagePickerUtil._privateConstructor();

  static final ImagePickerUtil _instance =
      ImagePickerUtil._privateConstructor();

  factory ImagePickerUtil() {
    return _instance;
  }

  // MethodChannel通道名称，需要与iOS端保持一致
  static const MethodChannel _channel = MethodChannel(
    'com.ttfluttersdk/image_picker',
  );

  File? _imageFile;

  /// 从相册选择图片
  /// 返回选择的图片路径，如果用户取消则返回null
  /// isAuth: 是否进行人脸审核
  /// isNoLimite: 是否不限制人脸  [这个只针对huoShan类型有效] 目前
  Future<String?> pickImageFromAlbum({
    bool isAuth = true,
    bool isNoLimite = false,
  }) async {
    try {
      if (!Platform.isIOS) {
        print('ImagePickerUtil: 当前平台不是iOS');
        return null;
      }

      // 调用iOS原生方法
      final String? imagePath = await _channel.invokeMethod(
        'pickImageFromAlbum',
      );

      if (imagePath != null && imagePath.isNotEmpty) {
        _imageFile = File(imagePath);
        NetFileModel newUrl = await _uploadImage(
          _imageFile!,
          isSave: true,
          isAuth: isAuth,
          isNoLimite: isNoLimite,
        ); // 去做上传阿里云、服务端审核的操作，传isSave为true，将本次的照片存入数据库
        print('newUrl: ${newUrl.sourceUrl}, ${newUrl.photoMd5}');
        // 服务端审核人脸

        if (newUrl.sourceUrl != null && newUrl.sourceUrl!.isNotEmpty) {
          return newUrl.sourceUrl;
        }
        return null;
      }
      return null;
    } on PlatformException catch (e) {
      print('ImagePickerUtil: 调用原生方法失败 - ${e.message}');
      return null;
    } catch (e) {
      print('ImagePickerUtil: 选择图片时发生错误 - $e');
      return null;
    }
  }

  /// 选择照片 不要记录到本地
  Future<NetFileModel?> pickImageFromAlbumBackModel() async {
    try {
      if (!Platform.isIOS) {
        print('ImagePickerUtil: 当前平台不是iOS');
        return null;
      }

      // 调用iOS原生方法
      final String? imagePath = await _channel.invokeMethod(
        'pickImageFromAlbum',
      );

      if (imagePath != null && imagePath.isNotEmpty) {
        _imageFile = File(imagePath);
        NetFileModel newUrl = await _uploadImage(
          _imageFile!,
          isSave: false,
          isAuth: false,
        ); // 去做上传阿里云、服务端审核的操作，传isSave为true，将本次的照片存入数据库
        print('newUrl: ${newUrl.sourceUrl}, ${newUrl.photoMd5}');
        return newUrl;
      }
      return null;
    } on PlatformException catch (e) {
      print('ImagePickerUtil: 调用原生方法失败 - ${e.message}');
      return null;
    } catch (e) {
      print('ImagePickerUtil: 选择图片时发生错误 - $e');
      return null;
    }
  }

  Future<String?> uploadImageToAliyun(String imagePath) async {
    try {
      if (!Platform.isIOS) {
        print('ImagePickerUtil: 当前平台不是iOS');
        return null;
      }

      if (imagePath.isNotEmpty) {
        _imageFile = File(imagePath);
        NetFileModel newUrl = await _uploadImage(
          _imageFile!,
          isSave: false,
        ); // 去做上传阿里云、服务端审核的操作，传isSave为true，将本次的照片存入数据库
        return newUrl.sourceUrl;
      }
      return null;
    } on PlatformException catch (e) {
      print('ImagePickerUtil: 调用原生方法失败 - ${e.message}');
      return null;
    } catch (e) {
      print('ImagePickerUtil: 选择图片时发生错误 - $e');
      return null;
    }
  }

  /// 从相机拍照
  /// 返回拍摄的图片路径，如果用户取消则返回null
  Future<String?> pickImageFromCamera() async {
    try {
      if (!Platform.isIOS) {
        print('ImagePickerUtil: 当前平台不是iOS');
        return null;
      }

      // 调用iOS原生方法
      final String? imagePath = await _channel.invokeMethod(
        'pickImageFromCamera',
      );

      if (imagePath != null && imagePath.isNotEmpty) {
        _imageFile = File(imagePath);
        NetFileModel newUrl = await _uploadImage(
          _imageFile!,
          isSave: true,
        ); // 去做上传阿里云、服务端审核的操作，传isSave为true，将本次的照片存入数据库
        print('newUrl: ${newUrl.sourceUrl}, ${newUrl.photoMd5}');
        if (newUrl.sourceUrl != null && newUrl.sourceUrl!.isNotEmpty) {
          return newUrl.sourceUrl;
        }
        return null;
      }
      return null;
    } on PlatformException catch (e) {
      print('ImagePickerUtil: 调用原生方法失败 - ${e.message}');
      return null;
    } catch (e) {
      print('ImagePickerUtil: 拍照时发生错误 - $e');
      return null;
    }
  }

  /// 从相机拍照并返回模型（包含URL和MD5）
  Future<NetFileModel?> pickImageFromCameraBackModel() async {
    try {
      if (!Platform.isIOS) {
        print('ImagePickerUtil: 当前平台不是iOS');
        return null;
      }

      // 调用iOS原生方法
      final String? imagePath = await _channel.invokeMethod(
        'pickImageFromCamera',
      );

      if (imagePath != null && imagePath.isNotEmpty) {
        _imageFile = File(imagePath);
        NetFileModel newUrl = await _uploadImage(
          _imageFile!,
          isSave: false,
        ); // 去做上传阿里云、服务端审核的操作，传isSave为true，将本次的照片存入数据库
        print('newUrl: ${newUrl.sourceUrl}, ${newUrl.photoMd5}');
        return newUrl;
      }
      return null;
    } on PlatformException catch (e) {
      print('ImagePickerUtil: 调用原生方法失败 - ${e.message}');
      return null;
    } catch (e) {
      print('ImagePickerUtil: 拍照时发生错误 - $e');
      return null;
    }
  }

  /// 选择图片并显示预览
  /// 用户选择图片后会自动弹出预览弹框
  Future<void> pickImageAndPreview() async {
    final imagePath = await pickImageFromAlbum();

    if (imagePath != null && imagePath.isNotEmpty) {
      // 显示图片预览弹框
      Get.dialog(
        ImagePreviewDialog(imagePath: imagePath),
        barrierDismissible: true, // 点击背景可关闭
      );
    }
  }

  String getMd5(Uint8List data) {
    // 计算 MD5 哈希
    final digest = md5.convert(data);
    // 返回 MD5 字符串
    return digest.toString();
  }

  Future<Uint8List> urlToUint8List(String imageUrl) async {
    final response = await Dio().get<Uint8List>(
      imageUrl,
      options: Options(responseType: ResponseType.bytes), // 关键：指定返回字节数据
    );
    return response.data!;
  }

  Future<dynamic> _uploadImage(
    File file, {
    bool isSave = false,
    bool isAuth = true,
    bool isNoLimite = false,
  }) async {
    try {
      EasyLoading.show(
        status: '上传中...',
        dismissOnTap: false,
        maskType: EasyLoadingMaskType.clear,
      );
      final result = await OssHandle().uploadPhoto(file);
      EasyLoading.dismiss();

      debugPrint('上传结果: ${result.toString()}');
      debugPrint('上传结果 - 源URL: ${result?.sourceUrl}');
      debugPrint('上传结果 - MD5: ${result?.photoMd5}');

      if (result!.sourceUrl!.isNotEmpty && isAuth == true) {
        final authRes = await OssHandle().authPhoto(result.sourceUrl ?? '');
        if (authRes == false) {
          EasyLoading.showError('上传的图片不符合要求');
          return;
        }
      }

      if (isSave && result.sourceUrl!.isNotEmpty) {
        if (isNoLimite) {
          UserPhotoRecordManagerNoLimite().add(
            result.sourceUrl ?? "",
            result.photoMd5 ?? "",
          );
        } else {
          UserPhotoRecordManager().add(
            result.sourceUrl ?? "",
            result.photoMd5 ?? "",
          );
        }
        EasyLoading.dismiss();
      }

      return result;
    } catch (e) {
      EasyLoading.dismiss();
      rethrow;
    }
  }
}
