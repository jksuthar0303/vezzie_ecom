import 'package:flutter/material.dart';
import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/const/api.dart';

class PaymentController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  bool loading = false;

  double _baseAmount = 0;
  int _selectedTip = 0;

  int get selectedTip => _selectedTip;
  double get totalPayable => _baseAmount + _selectedTip;

  /* ---------------- SET BASE AMOUNT ---------------- */

  void setBaseAmount(double amount) {
    _baseAmount = amount;
    notifyListeners();
  }

  /* ---------------- TIP SELECT / DESELECT ---------------- */

  void selectTip(int amount) {
    if (_selectedTip == amount) {
      _selectedTip = 0; // deselect
    } else {
      _selectedTip = amount;
    }
    notifyListeners();
  }

  /* ---------------- PLACE ORDER ---------------- */

  Future<void> placeOrder({
    required BuildContext context,
    required String addressId,
    required Function(String total) onSuccess,
  }) async {
    loading = true;
    notifyListeners();

    _api.httpPost(
      api: API.placeOrder,
      showLoader: true,
      parameters: {
        "address": addressId,
        "paymentMode": "COD",
        "tipAmount": _selectedTip,
      },
      success: (response) {
        loading = false;
        notifyListeners();

        final total =
            response["order"]["total"]?.toString() ?? totalPayable.toString();

        onSuccess(total);
      },
      failure: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  /* ---------------- RESET ---------------- */

  void reset() {
    _selectedTip = 0;
    _baseAmount = 0;
    loading = false;
    notifyListeners();
  }
}
