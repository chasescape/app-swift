import 'dart:convert';
import 'package:get/get.dart';

/* ========== 入口函数 ========== */
ModuleDetailRecord moduleDetailRecordFromJson(String str) =>
    ModuleDetailRecord.fromJson(json.decode(str));

String moduleDetailRecordToJson(ModuleDetailRecord data) =>
    json.encode(data.toJson());

/* ========== 主对象 ========== */
class ModuleDetailRecord {
  List<ItemList> itemList;
  int itemId;
  int mainId;
  int templateId;
  String templateName;
  String templateLink;
  String templateLinkNew;
  int categoryId;
  bool sound;
  String author;
  bool tiled;
  bool collectMark;
  String templateDesc;
  String imageStyle;
  int useCount;
  String? sourceType;
  int? width;
  int? height;
  List<FaceInfo>? faceInfos;
  int? tryTimes;

  /* 图片链接处理（保持原逻辑） */
  String get linkNew {
    return ModuleDetailRecord.getLinkNew(
      templateLinkNew,
      templateLink,
      ((Get.width - 48) / 2).toInt(),
    );
  }

  static String getLinkNew(
    String templateLinkNew,
    String templateLink,
    int width,
  ) {
    int scale = 5;
    if (templateLinkNew.isNotEmpty) {
      if (templateLinkNew.contains('.jpeg') ||
          templateLinkNew.contains('.jpg') ||
          templateLinkNew.contains('.png')) {
        int wWidth = (width * scale).toInt();
        String tail = "?x-oss-process=image/resize,w_$wWidth/format,webp";
        return templateLinkNew + tail;
      }
      return templateLinkNew;
    }
    return templateLink;
  }

  /* 构造器 */
  ModuleDetailRecord({
    required this.itemList,
    required this.itemId,
    required this.mainId,
    required this.templateId,
    required this.templateName,
    required this.templateLink,
    required this.templateLinkNew,
    required this.categoryId,
    required this.sound,
    required this.author,
    required this.tiled,
    required this.collectMark,
    required this.templateDesc,
    required this.imageStyle,
    required this.useCount,
    this.sourceType,
    this.width,
    this.height,
    this.faceInfos,
    this.tryTimes,
  });

  /* JSON → 对象 */
  factory ModuleDetailRecord.fromJson(Map<String, dynamic> json) =>
      ModuleDetailRecord(
        itemList:
            (json["itemList"] as List<dynamic>?)
                ?.map((e) => ItemList.fromJson(e))
                .toList() ??
            [],
        itemId: json["itemId"] ?? 0,
        mainId: json["mainId"] ?? 0,
        templateId: json["templateId"] ?? 0,
        templateName: json["templateName"] ?? "",
        templateLink: json["templateLink"] ?? '',
        templateLinkNew: json["templateLinkNew"] ?? '',
        categoryId: json["categoryId"] ?? 0,
        sound: json["sound"] ?? false,
        author: json["author"] ?? '',
        tiled: json["tiled"] ?? false,
        collectMark: json["collectMark"] ?? false,
        templateDesc: json["templateDesc"] ?? '',
        imageStyle: json["imageStyle"] ?? "",
        useCount: json["useCount"] ?? 0,
        sourceType: json["sourceType"],
        width: json["width"],
        height: json["height"],
        tryTimes: json["tryTimes"],
        faceInfos:
            (json["faceInfos"] as List<dynamic>?)
                ?.map((e) => FaceInfo.fromJson(e))
                .toList() ??
            [],
      );

  /* 对象 → JSON */
  Map<String, dynamic> toJson() => {
    "itemList": itemList.map((e) => e.toJson()).toList(),
    "itemId": itemId,
    "mainId": mainId,
    "templateId": templateId,
    "templateName": templateName,
    "templateLink": templateLink,
    "templateLinkNew": templateLinkNew,
    "categoryId": categoryId,
    "sound": sound,
    "author": author,
    "tiled": tiled,
    "collectMark": collectMark,
    "templateDesc": templateDesc,
    "imageStyle": imageStyle,
    "useCount": useCount,
    "sourceType": sourceType,
    "width": width,
    "height": height,
    "tryTimes": tryTimes,
    "faceInfos": faceInfos?.map((e) => e.toJson()).toList(),
  };

  factory ModuleDetailRecord.empty() => ModuleDetailRecord(
    itemList: [],
    itemId: 0,
    mainId: 0,
    templateId: 0,
    templateName: '',
    templateLink: '',
    templateLinkNew: '',
    categoryId: 0,
    sound: false,
    author: '',
    tiled: false,
    collectMark: false,
    templateDesc: '',
    imageStyle: '',
    useCount: 0,
  );
}

/* ========== 以下子对象保持原样 ========== */
class FaceInfo {
  String id;
  RectInfo rect;
  FaceInfo({required this.id, required this.rect});
  factory FaceInfo.fromJson(Map<String, dynamic> json) =>
      FaceInfo(id: json["id"], rect: RectInfo.fromJson(json["rect"]));
  Map<String, dynamic> toJson() => {"id": id, "rect": rect.toJson()};
}

class RectInfo {
  int x, y, w, h;
  RectInfo({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });
  factory RectInfo.fromJson(Map<String, dynamic> json) =>
      RectInfo(x: json["x"], y: json["y"], w: json["w"], h: json["h"]);
  Map<String, dynamic> toJson() => {"x": x, "y": y, "w": w, "h": h};
}

class ItemList {
  int itemId;
  int mainId;
  int templateId;
  String templateName;
  String templateLink;
  int categoryId;
  bool display;
  bool sound;
  String author;
  bool collectMark;
  String templateDesc;
  String? sourceType;
  int? width;
  int? height;
  String? extJson; // 新增字段

  ItemList({
    required this.itemId,
    required this.mainId,
    required this.templateId,
    required this.templateName,
    required this.templateLink,
    required this.categoryId,
    required this.display,
    required this.sound,
    required this.author,
    required this.collectMark,
    required this.templateDesc,
    this.sourceType,
    this.width,
    this.height,
    this.extJson,
  });

  String get linkNew {
    //(Get.width - 48) / 2
    return ModuleDetailRecord.getLinkNew(
      '',
      templateLink,
      ((Get.width - 48) / 2).toInt(),
    );
  }

  factory ItemList.fromJson(Map<String, dynamic> json) => ItemList(
    itemId: json["itemId"] ?? 0,
    mainId: json["mainId"] ?? 0,
    templateId: json["templateId"] ?? 0,
    templateName: json["templateName"] ?? '',
    templateLink: json["templateLink"] ?? '',
    categoryId: json["categoryId"] ?? 0,
    display: json["display"] ?? false,
    sound: json["sound"] ?? false,
    author: json["author"] ?? '',
    collectMark: json["collectMark"] ?? false,
    templateDesc: json["templateDesc"] ?? '',
    sourceType: json["sourceType"] ?? '',
    width: json["width"],
    height: json["height"],
    extJson: json["extJson"] ?? '',
  );

  Map<String, dynamic> toJson() => {
    "itemId": itemId,
    "mainId": mainId,
    "templateId": templateId,
    "templateName": templateName,
    "templateLink": templateLink,
    "categoryId": categoryId,
    "display": display,
    "sound": sound,
    "author": author,
    "collectMark": collectMark,
    "templateDesc": templateDesc,
    "sourceType": sourceType,
    "width": width,
    "height": height,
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
