// To parse this JSON data, do
//
//     final bannerUsedModel = bannerUsedModelFromJson(jsonString);

import 'dart:convert';

BannerUsedModel bannerUsedModelFromJson(String str) => BannerUsedModel.fromJson(json.decode(str));

String bannerUsedModelToJson(BannerUsedModel data) => json.encode(data.toJson());

class BannerUsedModel {
    List<BannerItemSubModel>? itemDtoList;

    BannerUsedModel({
        this.itemDtoList,
    });

    factory BannerUsedModel.fromJson(Map<String, dynamic> json) => BannerUsedModel(
        itemDtoList: json["itemDtoList"] == null ? [] : List<BannerItemSubModel>.from(json["itemDtoList"]!.map((x) => BannerItemSubModel.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "itemDtoList": itemDtoList == null ? [] : List<dynamic>.from(itemDtoList!.map((x) => x.toJson())),
    };
}

class BannerItemSubModel {
    int? id;
    int? itemJumpType;
    String? itemJumpId;
    int? moduleType;
    String? prdId;
    String? itemTitle;
    String? itemCoverImage;
    String? itemBackgroundImage;

    BannerItemSubModel({
        this.id,
        this.itemJumpType,
        this.itemJumpId,
        this.moduleType,
        this.prdId,
        this.itemTitle,
        this.itemCoverImage,
        this.itemBackgroundImage,
    });

    factory BannerItemSubModel.fromJson(Map<String, dynamic> json) => BannerItemSubModel(
        id: json["id"],
        itemJumpType: json["itemJumpType"],
        itemJumpId: json["itemJumpId"],
        moduleType: json["moduleType"],
        prdId: json["prdId"],
        itemTitle: json["itemTitle"],
        itemCoverImage: json["itemCoverImage"],
        itemBackgroundImage: json["itemBackgroundImage"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "itemJumpType": itemJumpType,
        "itemJumpId": itemJumpId,
        "moduleType": moduleType,
        "prdId": prdId,
        "itemTitle": itemTitle,
        "itemCoverImage": itemCoverImage,
        "itemBackgroundImage": itemBackgroundImage,
    };
}
