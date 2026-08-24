import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:action_broadcast/action_broadcast.dart';
import 'package:vezzie_ecom/src/module/detail_address/model/address_list_model.dart';

import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Data/local data/prefrence.dart';
import '../../Resource/const/api.dart';

class AddressController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  List<Address> addresses = [];
  bool isLoggedIn = false;
  bool isLoading = true;

  /* ---------------- INIT ---------------- */

  Future<void> init() async {
    final token = await Pref.getToken();
    isLoggedIn = token.isNotEmpty;

    if (isLoggedIn) {
      await fetchAddresses();
    } else {
      isLoading = false;
      notifyListeners();
    }
  }

  /* ---------------- API ---------------- */

  Future<void> fetchAddresses() async {
    isLoading = true;
    notifyListeners();

    _api.httpGet(
      api: API.addressList,
      showLoader: true,
      offlineSupport: true,
      offlineData: _handleResponse,
      success: _handleResponse,
      failure: (_) {
        isLoading = false;
        notifyListeners();
      },
    );
  }

  void _handleResponse(dynamic data) {
    final model = addressListModelFromJson(jsonEncode(data));
    addresses = model.address;

    if (addresses.isNotEmpty && addresses.every((e) => !e.isSelected)) {
      addresses.first.isSelected = true;
    }

    isLoading = false;
    notifyListeners();
  }

  /* ---------------- SELECTION ---------------- */

  void selectAddress(int index) {
    for (final e in addresses) {
      e.isSelected = false;
    }
    addresses[index].isSelected = true;
    notifyListeners();
  }

  void deselectAddress() {
    for (final e in addresses) {
      e.isSelected = false;
    }
    notifyListeners();
  }

  Address? get selectedAddress {
    try {
      return addresses.firstWhere((e) => e.isSelected);
    } catch (_) {
      return null;
    }
  }

  void clear() {
    addresses.clear();
    isLoading = false;
    isLoggedIn = false;
    notifyListeners();
  }

  /* ---------------- ADD ADDRESS ---------------- */

  Future<void> addAddress({
    required Map<String, dynamic> body,
    VoidCallback? onSuccess,
    void Function(String)? onFailure,
  }) async {
    isLoading = true;
    notifyListeners();

    await _api.httpPost(
      api: API.addNewAddress,
      showLoader: true,
      parameters: body,
      success: (_) async {
        await fetchAddresses();
        onSuccess?.call();
      },
      failure: (error) {
        isLoading = false;
        notifyListeners();
        onFailure?.call("Failed to add address. Please try again.");
      },
    );
  }

  /* ---------------- EDIT ADDRESS ---------------- */

  Future<void> editAddress({
    required String addressId,
    required Map<String, dynamic> body,
    VoidCallback? onSuccess,
    void Function(String)? onFailure,
  }) async {
    isLoading = true;
    notifyListeners();

    await _api.httpPost(
      api: "${API.updateAddress}/$addressId",
      showLoader: true,
      parameters: body,
      success: (_) async {
        await fetchAddresses();
        onSuccess?.call();
      },
      failure: (error) {
        isLoading = false;
        notifyListeners();
        onFailure?.call("Failed to update address. Please try again.");
      },
    );
  }

  /* ---------------- UPDATE COORDINATES ---------------- */

  Future<void> updateAddressCoordinates(String addressId, double lat, double lng) async {
    final body = {
      "lat": lat,
      "lng": lng,
    };

    isLoading = true;
    notifyListeners();

    await _api.httpPost(
      api: "${API.updateAddress}/$addressId",
      showLoader: true,
      parameters: body,
      success: (_) async {
        await fetchAddresses();
      },
      failure: (_) {
        isLoading = false;
        notifyListeners();
      },
    );
  }

  /* ---------------- DELETE ADDRESS ---------------- */

  Future<void> deleteAddress(String addressId) async {
    isLoading = true;
    notifyListeners();

    await _api.httpDelete(
      api: "${API.deleteAddress}/$addressId",
      showLoader: true,
      success: (_) async {
        await fetchAddresses();
      },
      failure: (_) {
        isLoading = false;
        notifyListeners();
      },
    );
  }

  /* ---------------- BROADCAST ---------------- */
}
