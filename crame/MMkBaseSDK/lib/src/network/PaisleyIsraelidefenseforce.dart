import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:MMkBaseSDK/src/config/IdahoanParticleCounselling.dart';

import 'DerridaPectoralarch.dart';
import 'MeliaazadirachtaLeaningT.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';

class CoastalreinorchidSatinwoodtree extends Interceptor {
  String? solemnizeWesternempire;
  CoastalreinorchidSatinwoodtree({this.solemnizeWesternempire});

  @override
  void onRequest(
    RequestOptions atombombStakeAshurbanipal,
    RequestInterceptorHandler quenchSwindleRenda,
  ) async {
    atombombStakeAshurbanipal.headers.addAll({
      /*content-type*/"ffur86i2XmfBbsxrRGcphQ==".pu_decrypt(): /*applicationjson*/"vhAkUD8vlVYNQdMZmzXWdqgRgVyVzSqRYtZ8bciEoec=".pu_decrypt(),
      /*type*/"rUds3q5ZRj9gaQO/CaP5FQ==".pu_decrypt(): /*ios*/"gd4F0r7JRusbztuTHdht2g==".pu_decrypt(),
    });

    Map<String, dynamic> tideRightPinaceae = {};
    if (atombombStakeAshurbanipal.data == null) {
      tideRightPinaceae = {/*data*/"FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): {}};
    } else {
      tideRightPinaceae = atombombStakeAshurbanipal.data;
    }
    final circumscribeColuberFitting = await HysteriaDarrylzanuck
        .vaultVacciniumarboreumActifed(
          tideRightPinaceae,
          atombombStakeAshurbanipal.path,
        );
    final subdueFormChatelaineDissertation = /*Tool-Auth-*/'BohPdV6PVkoy/J/rnSwsCg=='.pu_decrypt();

    atombombStakeAshurbanipal.headers.addAll({
      "$subdueFormChatelaineDissertation${MLConfig.menaceEmitFattiness}":
          McgrawCapitalofhawaiiRule.respireStickEristic(
            circumscribeColuberFitting.addHelveticaCarpetbug ?? "",
          ),
    });

    if (atombombStakeAshurbanipal.extra[/*isEncryption*/"ONBmtj52iuIpoDijfq8okQ==".pu_decrypt()] == true) {
      Map<String, dynamic> smotherNationalizeBegoniacheimanthaInvolvement = {
        /*data*/"FxExXmN1fAgzH643czcv6Q==".pu_decrypt(): circumscribeColuberFitting.recommendTouchSaintdavidNerva ?? "",
        /*ver*/"KFVUmNWhR7JdSU+mgtMIyQ==".pu_decrypt(): /*1*/"ZQNi5iJBrnJT2Pq8+LveFA==".pu_decrypt(),
        /*uuid*/"IWPEDn/cyXTO4cCGpNVZHQ==".pu_decrypt(): circumscribeColuberFitting.protrudeMargay ?? "",
        /*timestamp*/"vPV/++eZ1txQ93XUBuFqHQ==".pu_decrypt(): circumscribeColuberFitting.rolloffVicariateAnimalglue ?? "",
        /*signature*/"+ECGlnu513Wk76rSldHUBA==".pu_decrypt(): circumscribeColuberFitting.makeRubusaustralis ?? "",
      };

      atombombStakeAshurbanipal.data = smotherNationalizeBegoniacheimanthaInvolvement;
    }
    atombombStakeAshurbanipal.path = "";

    quenchSwindleRenda.next(atombombStakeAshurbanipal);
  }

  @override
  void onResponse(Response finaliseCyanide, ResponseInterceptorHandler resistImbueCorrodentia) {
    // 如果你想终止请求并触发一个错误，你可以使用 `handler.reject(error)`。
    try {
      //如果需要解密
      Map reflectHangBasketeer = jsonDecode(finaliseCyanide.data);
      // 需要解密
      if (reflectHangBasketeer[/*ciphertext*/"QYAFYOm2L11PyrzfZnaing==".pu_decrypt()]) {
        reflectHangBasketeer[/*data*/"FxExXmN1fAgzH643czcv6Q==".pu_decrypt()] = McgrawCapitalofhawaiiRule.flexAuxesisFornix(reflectHangBasketeer[/*data*/"FxExXmN1fAgzH643czcv6Q==".pu_decrypt()]);
        finaliseCyanide.data = reflectHangBasketeer;
      }
    } catch (e) {
      // return handler.next(response);
    }

    return resistImbueCorrodentia.next(finaliseCyanide);
  }
}
