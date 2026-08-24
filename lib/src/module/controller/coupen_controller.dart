import 'dart:convert';
import 'package:flutter/material.dart';
import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/const/api.dart';
import '../../Utils/genral/util.dart';
import '../detail_address/model/coupens_model.dart';

class CouponController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  /// STATE
  bool loading = false;
  bool applied = false;

  Map<String, dynamic> appliedCoupon = {};
  List<AvailableCoupon> coupons = [];

  /// INIT (cart se existing coupon aaye to)
  void init(Map<String, dynamic> cartCoupon) {
    appliedCoupon = cartCoupon;
    applied = appliedCoupon.isNotEmpty;
    fetchCoupons();
  }

  /// FETCH COUPONS
  Future<void> fetchCoupons() async {
    loading = true;
    notifyListeners();

    _api.httpGet(
      api: API.coupensAPI,
      success: (data) {
        coupons = couponCodeModelFromJson(json.encode(data)).availableCoupons;
        loading = false;
        notifyListeners();
      },
      failure: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  /// APPLY
  Future<void> apply(String code, BuildContext context) async {
    _api.httpGet(
      api: "${API.applyCoupens}$code",
      showLoader: true,
      success: (_) {
        appliedCoupon = {"code": code};
        applied = true;
        notifyListeners();
        Navigator.pop(context);
      },
      failure: (_) {
        Utils.toastMessage(context: context, message: "Coupon Not Available");
      },
    );
  }

  /// REMOVE
  Future<void> remove(BuildContext context) async {
    final code = appliedCoupon["code"];
    if (code == null) return;

    _api.httpGet(
      api: "${API.removeCoupens}$code",
      showLoader: true,
      success: (_) {
        appliedCoupon.clear();
        applied = false;
        notifyListeners();
      },
      failure: (_) {
        Utils.toastMessage(context: context, message: "Coupon Not Available");
      },
    );
  }

  void clear() {
    appliedCoupon.clear();
    applied = false;
    coupons.clear();
    loading = false;
    notifyListeners();
  }
}
