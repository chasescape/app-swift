import 'dart:convert';

import 'package:ttfluttersdk/util/appi_url.dart';
import 'package:ttfluttersdk/util/bridge_tool.dart';

class LoginPageService {
  ///   绑定手机号
  toBindPhone(String phone, String code) async {
    Map<String, dynamic> params = {
      "data": {"phone": phone, "code": code},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.login, params);

    final recordData = jsonDecode(re1.backData);

    return recordData;
  }

  ///   获取验证码
  getVerifyCode(String phone) async {
    Map<String, dynamic> params = {
      "data": {"phone": phone},
    };
    final re1 = await BridgeTool().postRequest(AppiUrl.sendCode, params);

    final recordData = jsonDecode(re1.backData);

    return recordData;
  }
}
