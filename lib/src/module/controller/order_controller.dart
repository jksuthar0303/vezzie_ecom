import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Data/Network/base_api_services.dart';
import 'package:vezzie_ecom/src/Data/Network/network_api_services.dart';
import 'package:vezzie_ecom/src/Resource/const/api.dart';
import '../home/models/my_order_model.dart';

class OrderController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  List<Order> orders = [];
  bool loading = false;

  /// 🔹 INIT (call once)
  Future<void> init() async {
    await fetchOrders();
  }

  /// 🔹 FETCH ORDERS
  Future<void> fetchOrders() async {
    loading = true;
    notifyListeners();

    _api.httpGet(
      api: API.myOrderListing,
      showLoader: true,
      success: (res) {
        final data = MyOrderListing.fromJson(res);
        orders = data.orders;
        loading = false;
        notifyListeners();
      },
      failure: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  /// 🔹 REFRESH
  Future<void> refresh() async {
    await fetchOrders();
  }

  /// 🔹 ORDER STATUS TEXT (UI helper)
  String getOrderStatusText(String status) {
    final s = status.toLowerCase();

    if (s.contains("created")) {
      return "Arriving in a few minutes";
    } else if (s.contains("paid")) {
      return "Order completed";
    } else {
      return "Your order has been cancelled";
    }
  }

  void clear() {
    orders.clear();
    loading = false;
    notifyListeners();
  }
}
