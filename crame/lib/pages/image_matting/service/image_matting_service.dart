import 'dart:async';
import 'dart:convert';
import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class ImageMattingService {
  /// 抠图接口
  static const String _mattingUrl =
      '/tool-wallpaper-service/api/ai/craft/common/enc/img/matting';

  /// 调用抠图接口
  /// [imgUrl] 图片URL
  /// [userImgMd5] 用户图片md5
  Future<MattingResult> mattingImage({
    required String imgUrl,
    String userImgMd5 = '',
  }) async {
    try {
      Map<String, dynamic> params = {
        "data": {
          'imgUrl': imgUrl,
          'sourceType': 'F_IMG_MATTING',
          'userImgMd5': userImgMd5,
        },
      };

      final response = await BridgeTool().postRequest(_mattingUrl, params);
      print('抠图响应: ${response.backData}');

      final re = jsonDecode(response.backData);

      // 检查是否需要充值/订阅
      if (re['success'] == false && re['message'] == '10006') {
        return MattingResult(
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
          return MattingResult(
            success: pollResult.url.isNotEmpty,
            requestId: requestId,
            message: pollResult.errorMsg,
            resultUrl: pollResult.url,
          );
        }

        return MattingResult(
          success: false,
          requestId: requestId,
          message: '',
          resultUrl: '',
        );
      }

      return MattingResult(
        success: false,
        message: re['msg'] ?? re['code'] ?? '处理失败',
      );
    } catch (e) {
      print('抠图接口错误: $e');
      return MattingResult(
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
  Future<MattingPollResult> _pollForResult(String requestId) async {
    Completer<MattingPollResult> completer = Completer<MattingPollResult>();
    int requestCount = 0;
    const int maxRequestCount = 10000; // 最大请求次数

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      requestCount++;

      // 检查是否超过最大请求次数
      if (requestCount > maxRequestCount) {
        print('抠图结果查询超时，已查询 $requestCount 次，停止查询');
        timer.cancel();
        if (!completer.isCompleted) {
          completer.complete(MattingPollResult(url: '', errorMsg: '处理超时'));
        }
        return;
      }

      try {
        final value = await _requestMergeResult(requestId);
        print('轮询第 $requestCount 次，结果: $value');

        if (value['status'] == 3) {
          // 处理失败
          final errorMsg = value['msg'] ?? value['errorMsg'] ?? value['message'] ?? '处理失败';
          print('抠图处理失败: $errorMsg');
          timer.cancel();
          if (!completer.isCompleted) {
            completer.complete(MattingPollResult(url: '', errorMsg: errorMsg));
          }
        } else if (value['status'] == 2) {
          // 处理成功
          final url = value['picComps']?[0]?['url'] ?? '';
          print('抠图处理成功，结果URL: $url');
          timer.cancel();
          if (!completer.isCompleted) {
            completer.complete(MattingPollResult(url: url, errorMsg: ''));
          }
        }
      } catch (e) {
        print('轮询出错: $e');
      }
    });

    return completer.future;
  }
}

/// 轮询结果
class MattingPollResult {
  final String url;
  final String errorMsg;

  MattingPollResult({
    required this.url,
    required this.errorMsg,
  });
}

class MattingResult {
  final bool success;
  final String requestId;
  final String message;
  final String resultUrl;
  final String errorCode;

  MattingResult({
    this.success = false,
    this.requestId = '',
    this.message = '',
    this.resultUrl = '',
    this.errorCode = '',
  });

  /// 是否需要充值/订阅会员
  bool get needSubscribe => errorCode == '10006';
}

