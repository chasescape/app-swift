import 'dart:async';
import 'dart:convert';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class EraseService {
  /// 擦除接口
  static const String _eraseUrl =
      '/tool-wallpaper-service/api/ai/craft/common/enc/img/erase';

  /// 调用擦除接口
  /// [imgUrl] 原始图片URL
  /// [imgWithShadeImage] 带有擦除标记的图片URL
  /// [userImgMd5] 用户图片md5
  Future<EraseResult> eraseImage({
    required String imgUrl,
    required String imgWithShadeImage,
    String userImgMd5 = '',
  }) async {
    try {
      Map<String, dynamic> params = {
        "data": {
          'imgUrl': imgUrl,
          'imgWithShadeImage': imgWithShadeImage,
          'sourceType': 'F_IMG_ERASE',
          'userImgMd5': userImgMd5,
        },
      };
      print('擦除参数: $params');
      final response = await BridgeTool().postRequest(_eraseUrl, params);
      print('擦除响应: ${response.backData}');

      final re = jsonDecode(response.backData);

      // 检查是否需要充值/订阅
      if (re['success'] == false && re['message'] == '10006') {
        return EraseResult(
          success: false,
          errorCode: '10006',
          message: re['code'] ?? '请充值或订阅会员',
        );
      }

      if (re['success'] == true && re['requestId'] != null) {
        final requestId = re['requestId'] ?? '';

        // 如果有 requestId，需要轮询获取最终结果
        if (requestId.isNotEmpty) {
          print('拿到requestId: $requestId，开始轮询获取结果');
          final pollResult = await _pollForResult(requestId);
          return EraseResult(
            success: pollResult.url.isNotEmpty,
            requestId: requestId,
            message: pollResult.errorMsg,
            resultUrl: pollResult.url,
          );
        }

        return EraseResult(
          success: false,
          requestId: requestId,
          message: '',
          resultUrl: '',
        );
      }

      return EraseResult(
        success: false,
        message: re['msg'] ?? re['code'] ?? '处理失败',
      );
    } catch (e) {
      print('擦除接口错误: $e');
      return EraseResult(
        success: false,
        message: '网络请求失败',
      );
    }
  }

  /// 查询合成结果
  Future<Map<String, dynamic>> _requestMergeResult(String requestId) async {
    Map<String, dynamic> params = {
      "data": {
        'requestId': requestId,
        'sourceType': 'ImageFaceSwap',
      },
    };
    print('轮询参数: $params');
    final response =
        await BridgeTool().postRequest(AppiUrl.mergeResult, params);
    print('轮询结果: ${response.backData}');
    return jsonDecode(response.backData);
  }

  /// 轮询获取最终结果
  Future<PollResult> _pollForResult(String requestId) async {
    Completer<PollResult> completer = Completer<PollResult>();
    int requestCount = 0;
    const int maxRequestCount = 100000; // 最大请求次数

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      requestCount++;

      // 检查是否超过最大请求次数
      if (requestCount > maxRequestCount) {
        print('擦除结果查询超时，已查询 $requestCount 次，停止查询');
        timer.cancel();
        if (!completer.isCompleted) {
          completer.complete(PollResult(url: '', errorMsg: '处理超时'));
        }
        return;
      }

      try {
        final value = await _requestMergeResult(requestId);
        print('轮询第 $requestCount 次，结果: $value');

        if (value['status'] == 3) {
          // 处理失败
          final errorMsg = value['msg'] ?? value['errorMsg'] ?? value['message'] ?? '处理失败';
          print('擦除处理失败: $errorMsg');
          timer.cancel();
          if (!completer.isCompleted) {
            completer.complete(PollResult(url: '', errorMsg: errorMsg));
          }
        } else if (value['status'] == 2) {
          // 处理成功
          final url = value['picComps']?[0]?['url'] ?? '';
          print('擦除处理成功，结果URL: $url');
          timer.cancel();
          if (!completer.isCompleted) {
            completer.complete(PollResult(url: url, errorMsg: ''));
          }
        }
      } catch (e) {
        print('轮询出错: $e');
      }
    });

    return completer.future;
  }
}

class EraseResult {
  final bool success;
  final String requestId;
  final String message;
  final String resultUrl;
  final String errorCode;

  EraseResult({
    this.success = false,
    this.requestId = '',
    this.message = '',
    this.resultUrl = '',
    this.errorCode = '',
  });

  /// 是否需要充值/订阅会员
  bool get needSubscribe => errorCode == '10006';
}

/// 轮询结果
class PollResult {
  final String url;
  final String errorMsg;

  PollResult({
    required this.url,
    required this.errorMsg,
  });
}

