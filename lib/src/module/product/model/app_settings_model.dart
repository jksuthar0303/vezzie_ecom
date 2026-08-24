// To parse this JSON data, do
//
//     final appSettings = appSettingsFromJson(jsonString);

import 'dart:convert';

AppSettings appSettingsFromJson(String str) => AppSettings.fromJson(json.decode(str));

String appSettingsToJson(AppSettings data) => json.encode(data.toJson());

class AppSettings {
    Settings settings;
    bool? isDelivery;
    dynamic zone;

    AppSettings({
        required this.settings,
        this.isDelivery,
        this.zone,
    });

    factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        settings: Settings.fromJson(json["settings"]),
        isDelivery: json["isDelivery"],
        zone: json["zone"],
    );

    Map<String, dynamic> toJson() => {
        "settings": settings.toJson(),
        "isDelivery": isDelivery,
        "zone": zone,
    };
}

class Settings {
    Banner banner;
    Banner banner2;
    String id;
    String appTitle;
    String appSlogan;
    List<String> carousel;
    List<String> carousel2;
    String appVersion;
    DateTime createdAt;
    DateTime updatedAt;
    int v;
    List<String> carouselOneUrl;
    List<String> carouselTwoUrl;

    Settings({
        required this.banner,
        required this.banner2,
        required this.id,
        required this.appTitle,
        required this.appSlogan,
        required this.carousel,
        required this.carousel2,
        required this.appVersion,
        required this.createdAt,
        required this.updatedAt,
        required this.v,
        required this.carouselOneUrl,
        required this.carouselTwoUrl,
    });

    factory Settings.fromJson(Map<String, dynamic> json) {
      final c1Urls = json["carousel_one_url"] ?? json["carouselOneUrl"] ?? [];
      final c2Urls = json["carousel_two_url"] ?? json["carouselTwoUrl"] ?? [];
      final c1 = json["carousel"] ?? json["carousel1"] ?? [];
      final c2 = json["carousel2"] ?? [];

      return Settings(
        banner: Banner.fromJson(json["banner"] ?? {}),
        banner2: Banner.fromJson(json["banner2"] ?? {}),
        id: json["_id"]?.toString() ?? "",
        appTitle: json["appTitle"]?.toString() ?? "",
        appSlogan: json["appSlogan"]?.toString() ?? "",
        carousel: List<String>.from((c1 as List).map((x) => x.toString())),
        carousel2: List<String>.from((c2 as List).map((x) => x.toString())),
        appVersion: json["appVersion"]?.toString() ?? "",
        createdAt: json["createdAt"] != null
            ? DateTime.tryParse(json["createdAt"].toString()) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json["updatedAt"] != null
            ? DateTime.tryParse(json["updatedAt"].toString()) ?? DateTime.now()
            : DateTime.now(),
        v: int.tryParse(json["__v"]?.toString() ?? "0") ?? 0,
        carouselOneUrl:
            List<String>.from((c1Urls as List).map((x) => x.toString())),
        carouselTwoUrl:
            List<String>.from((c2Urls as List).map((x) => x.toString())),
      );
    }

    Map<String, dynamic> toJson() => {
        "banner": banner.toJson(),
        "banner2": banner2.toJson(),
        "_id": id,
        "appTitle": appTitle,
        "appSlogan": appSlogan,
        "carousel": List<dynamic>.from(carousel.map((x) => x)),
        "carousel2": List<dynamic>.from(carousel2.map((x) => x)),
        "appVersion": appVersion,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
        "carousel_one_url": List<dynamic>.from(carouselOneUrl.map((x) => x)),
        "carousel_two_url": List<dynamic>.from(carouselTwoUrl.map((x) => x)),
    };
}

class Banner {
    String titleLeft;
    String title;
    String titleRight;
    String imgUrl;
    String routeId;

    Banner({
        required this.titleLeft,
        required this.title,
        required this.titleRight,
        required this.imgUrl,
        required this.routeId,
    });

    factory Banner.fromJson(Map<String, dynamic> json) => Banner(
        titleLeft: json["titleLeft"]?.toString() ?? "",
        title: json["title"]?.toString() ?? "",
        titleRight: json["titleRight"]?.toString() ?? "",
        imgUrl: json["imgUrl"]?.toString() ?? json["imageUrl"]?.toString() ?? "",
        routeId: json["routeID"]?.toString() ?? json["routeId"]?.toString() ?? "",
    );

    Map<String, dynamic> toJson() => {
        "titleLeft": titleLeft,
        "title": title,
        "titleRight": titleRight,
        "imgUrl": imgUrl,
        "routeID": routeId,
    };
}
