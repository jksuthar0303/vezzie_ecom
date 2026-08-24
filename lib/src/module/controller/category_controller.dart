import 'dart:convert';
import 'package:flutter/material.dart';

import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/const/api.dart';
import '../home/models/catogery.dart';

class CategoryController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  List<Categories> categories = [];
  bool loading = false;

  Future<void> fetchCategories() async {
    loading = true;
    notifyListeners();

    _api.httpGet(
      api: API.getCatogery,
      offlineSupport: true,
      success: (res) {
        categories = getCatogeryFromJson(json.encode(res)).categorys;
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
    categories.clear();
    loading = false;
    notifyListeners();
  }
}
