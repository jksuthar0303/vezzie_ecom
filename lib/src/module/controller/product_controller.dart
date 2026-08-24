import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Data/Network/base_api_services.dart';
import 'package:vezzie_ecom/src/Data/Network/network_api_services.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';
import 'package:vezzie_ecom/src/Resource/const/api.dart';
import 'package:vezzie_ecom/src/module/product/model/product_list_model.dart';

class ProductController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  final Map<String, List<Product>> _categoryProducts = {};

  bool loading = false;

  Map<String, List<Product>> get categoryProducts => _categoryProducts;

  /// 🔹 FETCH PRODUCTS FOR CATEGORY (HOME SECTIONS)
  Future<void> fetchProductsForCategory(String categoryId) async {
    loading = true;
    notifyListeners();

    final userId = await Pref.getUserID();

    _api.httpGet(
      api: "${API.getproduct}?category=$categoryId&userId=$userId",
      offlineSupport: true,
      success: (res) {
        final products = getProductFromJson(json.encode(res)).products;

        _categoryProducts[categoryId] = products;

        loading = false;
        notifyListeners();
      },
      failure: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  /// 🔹 FETCH MULTIPLE CATEGORIES AT ONCE
  Future<void> fetchHomeCategories(List<String> categoryIds) async {
    for (final id in categoryIds) {
      await fetchProductsForCategory(id);
    }
  }

  List<Product> productsByCategory(String categoryId) {
    return _categoryProducts[categoryId] ?? [];
  }

  void clear() {
    _categoryProducts.clear();
    loading = false;
    notifyListeners();
  }
}
