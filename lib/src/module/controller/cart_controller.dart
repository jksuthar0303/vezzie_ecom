import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/const/api.dart';
import '../home/models/cart_info_model.dart';

class CartController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  /* ---------------- CART INFO ---------------- */

  CartInfo _cartInfo = CartInfo.fromJson({
    "status": 200,
    "success": true,
    "error": null,
    "qty": 0,
    "subTotal": 0,
    "total": 0,
    "deliveryCharge": 0,
    "discount": 0,
  });

  CartInfo get cartInfo => _cartInfo;

  /* ---------------- LOADING STATES ---------------- */

  bool _initialLoading = false; // only first load / refresh
  bool _updating = false; // add / remove qty

  bool get initialLoading => _initialLoading;
  bool get updating => _updating;

  /* ---------------- CART DATA ---------------- */

  int _totalQty = 0;
  double _totalAmount = 0;

  final Map<String, int> _itemQty = {}; // productId -> qty
  final List<dynamic> _cartItems = [];

  int get totalQty => _totalQty;
  double get totalAmount => _totalAmount;
  bool get hasItems => _totalQty > 0;

  int qtyOf(String productId) => _itemQty[productId] ?? 0;
  List<dynamic> get cartItems => _cartItems;

  /* ---------------- INIT ---------------- */

  Future<void> init() async {
    await fetchCartView(initial: true);
    await getCartInfo();
  }

  /* ---------------- CART INFO API ---------------- */

  Future<void> getCartInfo() async {
    _api.httpGet(
      api: API.getCartInfo,
      showLoader: false,
      success: (response) {
        _cartInfo = cartInfoFromJson(json.encode(response));
        notifyListeners();
      },
      failure: (_) {},
    );
  }

  /* ---------------- CART VIEW API ---------------- */

  Future<void> fetchCartView({bool initial = false}) async {
    if (initial) {
      _initialLoading = true;
      notifyListeners();
    }

    _api.httpGet(
      api: API.cartView,
      showLoader: false,
      success: (response) {
        _itemQty.clear();
        _cartItems.clear();
        _totalQty = 0;
        _totalAmount = 0;

        final cartList = response['cart'] as List? ?? [];

        if (cartList.isNotEmpty) {
          final products = cartList.first['products'] as List? ?? [];

          for (final item in products) {
            final product = item['product'];
            final productId = product['_id'];
            final qty = (item['qty'] as num?)?.toInt() ?? 0;
            final price = double.tryParse(product['price'].toString()) ?? 0;

            _itemQty[productId] = qty;
            _cartItems.add(item);

            _totalQty += qty;
            _totalAmount += price * qty;
          }
        }

        _initialLoading = false;
        _updating = false;
        notifyListeners();

        getCartInfo(); // keep totals synced
      },
      failure: (_) {
        _initialLoading = false;
        _updating = false;
        notifyListeners();
      },
    );
  }

  /* ---------------- ADD PRODUCT ---------------- */

  void addToCart(String productId) {
    //  INSTANT UI UPDATE
    _itemQty[productId] = (_itemQty[productId] ?? 0) + 1;
    _totalQty += 1;
    notifyListeners();

    //  API CALL IN BACKGROUND
    _api.httpPost(
      api: API.addCart,
      parameters: {"product": productId},
      success: (_) {
        fetchCartView(); // sync later
      },
      failure: (_) {
        //  ROLLBACK
        _itemQty[productId] = (_itemQty[productId] ?? 1) - 1;
        if (_itemQty[productId]! <= 0) {
          _itemQty.remove(productId);
        }
        _totalQty -= 1;
        notifyListeners();
      },
    );
  }

  /* ---------------- REMOVE PRODUCT ---------------- */

  void removeFromCart(String productId) {
    if ((_itemQty[productId] ?? 0) == 0) return;

    // 🔹 INSTANT UI UPDATE
    _itemQty[productId] = _itemQty[productId]! - 1;
    _totalQty -= 1;

    if (_itemQty[productId]! <= 0) {
      _itemQty.remove(productId);
    }

    notifyListeners();

    // 🔹 API CALL
    _api.httpPost(
      api: API.removeFromCart,
      parameters: {"product": productId},
      success: (_) {
        fetchCartView(); // sync later
      },
      failure: (_) {
        //  ROLLBACK
        _itemQty[productId] = (_itemQty[productId] ?? 0) + 1;
        _totalQty += 1;
        notifyListeners();
      },
    );
  }

  void clear() {
    _itemQty.clear();
    _cartItems.clear();
    _totalQty = 0;
    _totalAmount = 0;
    notifyListeners();
  }
}
