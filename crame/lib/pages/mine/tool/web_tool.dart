import 'package:MMkBaseSDK/MMkBaseSDK.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/route/route_name.dart';
/*
【腾讯文档】魅力相机-ios隐私政策
https://docs.qq.com/doc/DV1hxRnRyTVdWVEdo

【腾讯文档】魅力相机-ios用户协议
https://docs.qq.com/doc/DV1JQRWhaZUR1b2NK

【腾讯文档】魅力相机付费会员服务协议
https://docs.qq.com/doc/DV3F3WGFQVGVjUmp0

【腾讯文档】魅力相机自动续费服务协议
https://docs.qq.com/doc/DV0NYV2p5eHBLcUhV
*/

class WebTool {
  static tomember() {
    Get.toNamed(
      RouteName.mineWebViewPage,
      arguments: {'title': '会员服务协议', 'url': 'https://docs.qq.com/doc/DV3F3WGFQVGVjUmp0'},
    );
  }

  static toAuto() {
    Get.toNamed(
      RouteName.mineWebViewPage,
      arguments: {'title': '自动续费协议', 'url': 'https://docs.qq.com/doc/DV0NYV2p5eHBLcUhV'},
    );
  }

  static toPrivacy() {
    Get.toNamed(
      RouteName.mineWebViewPage,
      arguments: {'title': '隐私政策', 'url': 'https://docs.qq.com/doc/DV1hxRnRyTVdWVEdo'},
    );
  }
  static toUser() {
    Get.toNamed(
      RouteName.mineWebViewPage,
      arguments: {'title': '用户协议', 'url': 'https://docs.qq.com/doc/DV1JQRWhaZUR1b2NK'},
    );
  }

  static toCustomer() async{
        String contactUrl =
            await BergallCoordination.overstretchPieceCarnality.dilateHavenot;
        Get.toNamed(
          RouteName.mineWebViewPage,
          arguments: {'title': '联系客服', 'url': contactUrl},
        );
  }

  /// 使用说明 https://docs.qq.com/doc/DV1ZSU0xzR25WWHZQ
  static toUseNote() {
    Get.toNamed(
      RouteName.mineWebViewPage,
      arguments: {'title': '使用说明', 'url': 'https://docs.qq.com/doc/DV1ZSU0xzR25WWHZQ'},
    );
  }
}
