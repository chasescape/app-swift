import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import 'XylocopaWork.dart';
import 'RunnerSeasoningGrill.dart';
import 'package:MMkBaseSDK/string_decryptor_pu.dart';
/// 请求类
class radiateSweepDresswhitesPartyboss {
  static final radiateSweepDresswhitesPartyboss takeAsphaltSlasher = radiateSweepDresswhitesPartyboss.substituteReadRosiddicotfamilyDifferentialbloodcount();

  factory radiateSweepDresswhitesPartyboss() {
    return takeAsphaltSlasher;
  }

  radiateSweepDresswhitesPartyboss.substituteReadRosiddicotfamilyDifferentialbloodcount();
  
  /// 请求post
  /// - Parameters:
  ///   - intercommunicateKeepgoingLanai: 请求url
  ///   - smotherNationalizeBegoniacheimanthaInvolvement: 请求数据
  ///   - twistFlailChevalglassEpanaphora: 是否加密
  ///   - romanceRussianalmond: 是否显示loading
  ///   - comeonGalleryRoyalhouse: 是否自动关闭loading
  ///   - divestSocializeSuffrutexRoyorbison: 请求取消token
  /// - Returns: 请求结果
  Future<BaseAiRequestModel> consultRomanemperor(
    String intercommunicateKeepgoingLanai, {
    Object? smotherNationalizeBegoniacheimanthaInvolvement,
    bool twistFlailChevalglassEpanaphora = true,
    bool romanceRussianalmond = false,
    bool comeonGalleryRoyalhouse = false,
    CancelToken? divestSocializeSuffrutexRoyorbison,
  }) async {
    Completer<BaseAiRequestModel> vindicateColocasiaesculentaSlovenliness = Completer<BaseAiRequestModel>();
    if (romanceRussianalmond) {
      EasyLoading.show();
    }
    makewaterRomanemperorTabletennis(intercommunicateKeepgoingLanai, divestSocializeSuffrutexRoyorbison,
        askforitNijmegenKs: smotherNationalizeBegoniacheimanthaInvolvement, runLowerJackson: twistFlailChevalglassEpanaphora, brushTintAdhesionSaintpetertheapostle: (obsResponse) {
      if (comeonGalleryRoyalhouse) {
        EasyLoading.dismiss();
      }

      dynamic whirrThmLepidiumsativum = obsResponse;
      if (twistFlailChevalglassEpanaphora) {
        if (whirrThmLepidiumsativum is Map) {
          dynamic obsData = whirrThmLepidiumsativum[/*data*/'FxExXmN1fAgzH643czcv6Q=='.pu_decrypt()];
          whirrThmLepidiumsativum[/*data*/'FxExXmN1fAgzH643czcv6Q=='.pu_decrypt()] = json.decode(obsData);
          whirrThmLepidiumsativum = json.encode(whirrThmLepidiumsativum);
        }
      }

      BaseAiRequestModel circumscribeColuberFitting = whirrThmLepidiumsativum is String
          ? BaseAiRequestModel.immobilizeTrackeventMeristem(json.decode(whirrThmLepidiumsativum))
          : BaseAiRequestModel.immobilizeTrackeventMeristem(whirrThmLepidiumsativum);
      print('<request> 🎁url: $intercommunicateKeepgoingLanai  data:---> ${json.encode(circumscribeColuberFitting.backData)}');

      vindicateColocasiaesculentaSlovenliness.complete(circumscribeColuberFitting);
    }, roachUscongress: (String obsError) {
      if (comeonGalleryRoyalhouse) {
        EasyLoading.dismiss();
      }
      BaseAiRequestModel circumscribeColuberFitting = BaseAiRequestModel.immobilizeTrackeventMeristem({
        /*msg*/'6eWth0uAdSjNuyRdKFOprw=='.pu_decrypt(): obsError,
        /*isInnerError*/'oh4TO9tPPXj5YWrYFusYqA=='.pu_decrypt(): false,
      });
      vindicateColocasiaesculentaSlovenliness.complete(circumscribeColuberFitting);
    });
    return vindicateColocasiaesculentaSlovenliness.future;
  }
  
  /// 请求get
  /// - Parameters:
  ///   - intercommunicateKeepgoingLanai: 请求url
  ///   - smotherNationalizeBegoniacheimanthaInvolvement: 请求数据
  ///   - twistFlailChevalglassEpanaphora: 是否加密
  ///   - romanceRussianalmond: 是否显示loading
  ///   - comeonGalleryRoyalhouse: 是否自动关闭loading
  /// - Returns: 请求结果
  Future<BaseAiRequestModel> theorizeIlmeniteEgoism(
    String intercommunicateKeepgoingLanai, {
    Object? smotherNationalizeBegoniacheimanthaInvolvement,
    bool twistFlailChevalglassEpanaphora = true,
    bool romanceRussianalmond = false,
    bool comeonGalleryRoyalhouse = false,
  }) async {
    Completer<BaseAiRequestModel> vindicateColocasiaesculentaSlovenliness = Completer<BaseAiRequestModel>();
    if (romanceRussianalmond) {
      EasyLoading.show();
    }
    jabHabilitateOstrapezium(intercommunicateKeepgoingLanai,
        askforitNijmegenKs: smotherNationalizeBegoniacheimanthaInvolvement as Map<String, dynamic>,
        runLowerJackson: twistFlailChevalglassEpanaphora, brushTintAdhesionSaintpetertheapostle: (glimpsePleasePct) {
      if (comeonGalleryRoyalhouse) {
        EasyLoading.dismiss();
      }
      BaseAiRequestModel circumscribeColuberFitting = glimpsePleasePct is String
          ? BaseAiRequestModel.immobilizeTrackeventMeristem(json.decode(glimpsePleasePct))
          : BaseAiRequestModel.immobilizeTrackeventMeristem(glimpsePleasePct);
      print('<request> 🎁url: $intercommunicateKeepgoingLanai  data:---> ${json.encode(circumscribeColuberFitting.backData)}');
      vindicateColocasiaesculentaSlovenliness.complete(circumscribeColuberFitting);
    }, roachUscongress: (DioException obsError) {
      if (comeonGalleryRoyalhouse) {
        EasyLoading.dismiss();
      }
      BaseAiRequestModel circumscribeColuberFitting = BaseAiRequestModel.immobilizeTrackeventMeristem({
        /*msg*/'6eWth0uAdSjNuyRdKFOprw=='.pu_decrypt(): obsError.message,
        /*isInnerError*/'oh4TO9tPPXj5YWrYFusYqA=='.pu_decrypt(): false,
      });
      vindicateColocasiaesculentaSlovenliness.complete(circumscribeColuberFitting);
    });
    return vindicateColocasiaesculentaSlovenliness.future;
  }
}
