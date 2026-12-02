// To parse this JSON data, do
//
//     final homeTemplateModel = homeTemplateModelFromJson(jsonString);

import 'dart:convert';

HomeTemplateModel homeTemplateModelFromJson(String str) =>
    HomeTemplateModel.fromJson(json.decode(str));

String homeTemplateModelToJson(HomeTemplateModel data) =>
    json.encode(data.toJson());

class HomeTemplateModel {
  List<HomeRecord>? records;
  int? total;
  int? size;
  int? current;
  List<dynamic>? orders;
  bool? optimizeCountSql;
  bool? isSearchCount;
  bool? hitCount;

  HomeTemplateModel({
    this.records,
    this.total,
    this.size,
    this.current,
    this.orders,
    this.optimizeCountSql,
    this.isSearchCount,
    this.hitCount,
  });

  factory HomeTemplateModel.fromJson(Map<String, dynamic> json) =>
      HomeTemplateModel(
        records: json["records"] == null
            ? []
            : List<HomeRecord>.from(
                json["records"]!.map((x) => HomeRecord.fromJson(x)),
              ),
        total: json["total"],
        size: json["size"],
        current: json["current"],
        orders: json["orders"] == null
            ? []
            : List<dynamic>.from(json["orders"]!.map((x) => x)),
        optimizeCountSql: json["optimizeCountSql"],
        isSearchCount: json["isSearchCount"],
        hitCount: json["hitCount"],
      );

  Map<String, dynamic> toJson() => {
    "records": records == null
        ? []
        : List<dynamic>.from(records!.map((x) => x.toJson())),
    "total": total,
    "size": size,
    "current": current,
    "orders": orders == null ? [] : List<dynamic>.from(orders!.map((x) => x)),
    "optimizeCountSql": optimizeCountSql,
    "isSearchCount": isSearchCount,
    "hitCount": hitCount,
  };
}

class HomeRecord {
  List<HomeRecord>? itemList;
  int? itemId;
  int? mainId;
  int? templateId;
  String? templateName;
  String? templateLink;
  String? templateLinkNew;
  int? categoryId;
  bool? sound;
  String? author;
  SourceType? sourceType;
  bool? tiled;
  bool? collectMark;
  String? templateDesc;
  int? useCount;
  ExtJson? extJson;
  bool? freeUse;
  bool? display;
  
  /// 获取使用的链接地址，针对图片做了处理
  String get useLinkUrl {
    if (templateLink == null) {
      return '';
    }
    if (templateLink!.endsWith('.jpeg') ||
        templateLink!.endsWith('.jpg') ||
        templateLink!.endsWith('.png')) {
      // 假设宽度是300
      int width = 180;
      int scale = 3;
      int newUrlWidth = width * scale;
      String tail =
          "?x-oss-process=image/resize,w_${newUrlWidth}/format,webp";
      return templateLink! + tail;
    }
    return templateLink!;
  }

  HomeRecord({
    this.itemList,
    this.itemId,
    this.mainId,
    this.templateId,
    this.templateName,
    this.templateLink,
    this.templateLinkNew,
    this.categoryId,
    this.sound,
    this.author,
    this.sourceType,
    this.tiled,
    this.collectMark,
    this.templateDesc,
    this.useCount,
    this.extJson,
    this.freeUse,
    this.display,
  });

  factory HomeRecord.fromJson(Map<String, dynamic> json) => HomeRecord(
    itemList: json["itemList"] == null
        ? []
        : List<HomeRecord>.from(json["itemList"]!.map((x) => HomeRecord.fromJson(x))),
    itemId: json["itemId"],
    mainId: json["mainId"],
    templateId: json["templateId"],
    templateName: json["templateName"],
    templateLink: json["templateLink"],
    templateLinkNew: json["templateLinkNew"],
    categoryId: json["categoryId"],
    sound: json["sound"],
    author: json["author"],
    sourceType: sourceTypeValues.map[json["sourceType"]] ?? SourceType.VIDEO_FACE_SWAP,
    tiled: json["tiled"],
    collectMark: json["collectMark"],
    templateDesc: json["templateDesc"],
    useCount: json["useCount"],
    extJson: json["extJson"] == null ? null : extJsonValues.map[json["extJson"]],
    freeUse: json["freeUse"],
    display: json["display"],
  );

  Map<String, dynamic> toJson() => {
    "itemList": itemList == null
        ? []
        : List<dynamic>.from(itemList!.map((x) => x.toJson())),
    "itemId": itemId,
    "mainId": mainId,
    "templateId": templateId,
    "templateName": templateName,
    "templateLink": templateLink,
    "templateLinkNew": templateLinkNew,
    "categoryId": categoryId,
    "sound": sound,
    "author": author,
    "sourceType": sourceTypeValues.reverse[sourceType],
    "tiled": tiled,
    "collectMark": collectMark,
    "templateDesc": templateDesc,
    "useCount": useCount,
    "extJson": extJsonValues.reverse[extJson],
    "freeUse": freeUse,
    "display": display,
  };
}

enum ExtJson { NULL }

final extJsonValues = EnumValues({"null": ExtJson.NULL});

enum SourceType { VIDEO_FACE_SWAP }

final sourceTypeValues = EnumValues({
  "VideoFaceSwap": SourceType.VIDEO_FACE_SWAP,
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
