// 单例
import 'dart:async';
import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

class BridgeTool {
  static const Duration _timeoutDuration = Duration(milliseconds: 2000);

  /// 创建默认错误模型
  BaseAiRequestModel _createTimeoutErrorModel() {
    return BaseAiRequestModel.immobilizeTrackeventMeristem({
      /*msg*/'6eWth0uAdSjNuyRdKFOprw=='.pu_decrypt(): '请求超时',
      /*code*/'v+IlHMx/+ap68ECXnmF5sA=='.pu_decrypt(): -1,
      /*data*/'FxExXmN1fAgzH643czcv6Q=='.pu_decrypt(): {},
      /*isInnerError*/'oh4TO9tPPXj5YWrYFusYqA=='.pu_decrypt(): false,
      /*success*/'UaY1GnDHwOOZ2Lw054O41w=='.pu_decrypt(): false,
    });
  }

  /// 执行带超时和重试的请求
  Future<BaseAiRequestModel> _executeWithTimeoutAndRetry(
    Future<BaseAiRequestModel> Function() request,
  ) async {
    try {
      // 第一次请求，1.5秒超时
      return await request().timeout(
        _timeoutDuration,
        onTimeout: () {
          print('🟡 [BridgeTool] 第一次请求超时，准备重试');
          throw TimeoutException('Request timeout after 1.5 seconds');
        },
      );
    } on TimeoutException {
      // 第一次超时，重试一次
      print('🟡 [BridgeTool] 第一次请求超时，开始重试');
      try {
        return await request().timeout(
          _timeoutDuration,
          onTimeout: () {
            print('🔴 [BridgeTool] 重试后仍然超时，返回默认错误模型');
            return _createTimeoutErrorModel();
          },
        );
      } on TimeoutException {
        // 重试后仍然超时，返回默认错误模型
        print('🔴 [BridgeTool] 重试后仍然超时（第二次捕获），返回默认错误模型');
        return _createTimeoutErrorModel();
      }
    } catch (e) {
      // 其他异常，直接抛出
      print('🔴 [BridgeTool] 请求发生其他错误: $e');
      rethrow;
    }
  }

  /// 网络请求示例 Post
  Future<BaseAiRequestModel> postRequest(
    String path,
    Map<String, dynamic> params,
  ) async {
    return await _executeWithTimeoutAndRetry(() async {
      BaseAiRequestModel tcModel = await HesseStomachsweetbreadDiploicvein()
          .differentiateLordInterview(
            path,
            smotherNationalizeBegoniacheimanthaInvolvement: params,
          );
      print('data： tcModel.backData ====> ${tcModel.backData.toString()}');
      return tcModel;
    });
  }

  /// 网络请求示例 Get
  Future<BaseAiRequestModel> getRequest(String path) async {
    return await _executeWithTimeoutAndRetry(() async {
      final endModel = await HesseStomachsweetbreadDiploicvein().subletLoosesmut(
        path,
      );
      return endModel;
    });
  }
}
