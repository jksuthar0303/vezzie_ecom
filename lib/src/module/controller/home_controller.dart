import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/const/api.dart';
import '../../Data/local data/prefrence.dart';
import '../product/model/app_settings_model.dart';
import '../product/model/carousle_url_model.dart';

class HomeController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  AppSettings? appSetting;
  List<CarousleUrlModel> carouselOne = [];
  List<CarousleUrlModel> carouselTwo = [];

  bool loading = false;

  Future<void> getAppSetting({double? lat, double? lng}) async {
    loading = true;
    notifyListeners();

    double? activeLat = lat ?? await Pref.getLatitude();
    double? activeLng = lng ?? await Pref.getLongitude();

    String endpoint = API.appSettings;
    if (activeLat != null && activeLng != null) {
      endpoint = "${API.appSettings}?lat=$activeLat&lng=$activeLng";
    }

    _api.httpGet(
      api: endpoint,
      offlineSupport: true,
      success: (res) {
        debugPrint("🔍 [HomeController] AppSettings raw: $res");
        try {
          appSetting = appSettingsFromJson(json.encode(res));

          carouselOne.clear();
          carouselTwo.clear();

          for (int i = 0; i < appSetting!.settings.carouselOneUrl.length; i++) {
            final String url = appSetting!.settings.carouselOneUrl[i];
            if (url.isNotEmpty) {
              final String carouselId = (i < appSetting!.settings.carousel.length)
                  ? appSetting!.settings.carousel[i]
                  : "";
              carouselOne.add(CarousleUrlModel.fromJson({
                "image": url,
                "id": carouselId,
              }));
            }
          }

          for (int i = 0; i < appSetting!.settings.carouselTwoUrl.length; i++) {
            final String url = appSetting!.settings.carouselTwoUrl[i];
            if (url.isNotEmpty) {
              final String carouselId = (i < appSetting!.settings.carousel2.length)
                  ? appSetting!.settings.carousel2[i]
                  : "";
              carouselTwo.add(CarousleUrlModel.fromJson({
                "image": url,
                "id": carouselId,
              }));
            }
          }
          debugPrint("🔍 [HomeController] CarouselOne count: ${carouselOne.length} | CarouselTwo count: ${carouselTwo.length}");
        } catch (e) {
          debugPrint("⚠️ [HomeController] Error parsing AppSettings: $e");
        }

        loading = false;
        notifyListeners();
      },
      failure: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  void clear() {
    appSetting = null;
    carouselOne.clear();
    carouselTwo.clear();
    loading = false;
    notifyListeners();
  }
}
