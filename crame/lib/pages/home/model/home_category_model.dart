// To parse this JSON data, do
//
//     final homeCategoryModel = homeCategoryModelFromJson(jsonString);

import 'dart:convert';

HomeCategoryModel homeCategoryModelFromJson(String str) => HomeCategoryModel.fromJson(json.decode(str));

String homeCategoryModelToJson(HomeCategoryModel data) => json.encode(data.toJson());

class HomeCategoryModel {
    List<CategoryList>? categoryList;

    HomeCategoryModel({
        this.categoryList,
    });

    factory HomeCategoryModel.fromJson(Map<String, dynamic> json) => HomeCategoryModel(
        categoryList: json["categoryList"] == null ? [] : List<CategoryList>.from(json["categoryList"]!.map((x) => CategoryList.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "categoryList": categoryList == null ? [] : List<dynamic>.from(categoryList!.map((x) => x.toJson())),
    };
}

class CategoryList {
    int? id;
    int? type;
    String? name;
    String? beforeIcon;
    String? afterIcon;
    String? introduce;
    String? backgroundUrl;
    int? sort;
    String? categoryGroup;
    int? sortValue;

    CategoryList({
        this.id,
        this.type,
        this.name,
        this.beforeIcon,
        this.afterIcon,
        this.introduce,
        this.backgroundUrl,
        this.sort,
        this.categoryGroup,
        this.sortValue,
    });

    factory CategoryList.fromJson(Map<String, dynamic> json) => CategoryList(
        id: json["id"],
        type: json["type"],
        name: json["name"],
        beforeIcon: json["beforeIcon"],
        afterIcon: json["afterIcon"],
        introduce: json["introduce"],
        backgroundUrl: json["backgroundUrl"],
        sort: json["sort"],
        categoryGroup: json["categoryGroup"],
        sortValue: json["sortValue"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "name": name,
        "beforeIcon": beforeIcon,
        "afterIcon": afterIcon,
        "introduce": introduce,
        "backgroundUrl": backgroundUrl,
        "sort": sort,
        "categoryGroup": categoryGroup,
        "sortValue": sortValue,
    };
}
