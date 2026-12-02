import 'dart:convert';

ModuleCategoryModel moduleCategoryModelFromJson(String str) => ModuleCategoryModel.fromJson(json.decode(str));

String moduleCategoryModelToJson(ModuleCategoryModel data) => json.encode(data.toJson());

class ModuleCategoryModel {
    List<CategoryList>? categoryList;

    ModuleCategoryModel({
        this.categoryList,
    });

    factory ModuleCategoryModel.fromJson(Map<String, dynamic> json) => ModuleCategoryModel(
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
