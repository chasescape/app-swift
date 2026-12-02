import 'dart:io';

class OssDataModel {
  String? accessKeyId;
  String? accessKeySecret;
  String? securityToken;
  String? requestId;
  String? endpoint;
  String? objectKey;
  String? bucket;
  String? expiration;

  OssDataModel({
    this.accessKeyId,
    this.accessKeySecret,
    this.securityToken,
    this.requestId,
    this.endpoint,
    this.objectKey,
    this.bucket,
    this.expiration,
  });

  OssDataModel.fromJson(Map<String, dynamic> json) {
    accessKeyId = json['accessKeyId'];
    accessKeySecret = json['accessKeySecret'];
    securityToken = json['securityToken'];
    requestId = json['requestId'];
    endpoint = json['endpoint'];
    objectKey = json['objectKey'];
    bucket = json['bucket'];
    expiration = json['expiration'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['accessKeyId'] = this.accessKeyId;
    data['accessKeySecret'] = this.accessKeySecret;
    data['securityToken'] = this.securityToken;
    data['requestId'] = this.requestId;
    data['endpoint'] = this.endpoint;
    data['objectKey'] = this.objectKey;
    data['bucket'] = this.bucket;
    data['expiration'] = this.expiration;
    return data;
  }
}

class OssSignInfoModel {
  String? contentType;
  String? signUrl;
  String? sourceUrl;
  String? sourceOssUrl;

  OssSignInfoModel({
    this.contentType,
    this.signUrl,
    this.sourceUrl,
    this.sourceOssUrl,
  });

  OssSignInfoModel.fromJson(Map<String, dynamic> json) {
    contentType = json['contentType'];
    signUrl = json['signUrl'];
    sourceUrl = json['sourceUrl'];
    sourceOssUrl = json['sourceOssUrl'];
  }
}

class NetFileModel {
  String? photoMd5;
  String? sourceUrl;
  File? sourceFile;

  NetFileModel({this.photoMd5, this.sourceUrl});

  NetFileModel.fromJson(Map<String, dynamic> json) {
    photoMd5 = json['photoMd5'];
    sourceUrl = json['sourceUrl'];
  }
}

class OssHandleResonse {}
