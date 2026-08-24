import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:action_broadcast/action_broadcast.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/module/detail_address/model/get_profile_model.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';

import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Resource/const/api.dart';
import '../../Utils/genral/util.dart';

class ProfileController extends ChangeNotifier {
  final BaseAPiServices _api = NetworkApiService();

  bool loading = false;

  /// form controllers
  final TextEditingController fullName = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController addressLine2 = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController state = TextEditingController();
  final TextEditingController pinCode = TextEditingController();

  /* ---------------- PROFILE DATA ---------------- */

  Future<void> loadProfile({
    required bool addNewAddress,
    required String mobileNumber,
  }) async {
    if (addNewAddress) {
      if (mobileNumber.isNotEmpty) {
        mobile.text = mobileNumber;
      }
      return;
    }

    loading = true;
    notifyListeners();

    _api.httpGet(
      api: API.getProfileData,
      showLoader: true,
      success: (success) {
        final data = getProfileDataFromJson(json.encode(success)).data;

        fullName.text = data.name;
        email.text = data.email;
        mobile.text = data.mobile.toString();
        address.text = data.address;
        city.text = data.city;
        state.text = data.state;
        pinCode.text = data.pinCode;

        if (mobileNumber.isNotEmpty) {
          mobile.text = mobileNumber;
        }

        loading = false;
        notifyListeners();
      },
      failure: (_) {
        if (mobileNumber.isNotEmpty) {
          mobile.text = mobileNumber;
        }
        loading = false;
        notifyListeners();
      },
    );
  }

  /* ---------------- ADD ADDRESS ---------------- */

  Future<void> addNewAddress(BuildContext context) async {
    final body = {
      "name": fullName.text.trim(),
      "mobile": mobile.text.trim(),
      "addressLineOne": address.text.trim(),
      "addressLineTwo": addressLine2.text.trim(),
      "city": city.text.trim(),
      "state": state.text.trim(),
      "pinCode": pinCode.text.trim(),
    };

    loading = true;
    notifyListeners();

    _api.httpPost(
      api: API.addNewAddress,
      showLoader: true,
      parameters: body,
      success: (_) {
        loading = false;
        notifyListeners();
        context.read<AddressController>().fetchAddresses();
        Navigator.pop(context);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          Utils.toastMessage(
            context: context,
            message: "New Address Added",
          );
        });
      },
      failure: (_) {
        loading = false;
        notifyListeners();
        Utils.flushBarErrorMessage(
          message:
              "Something went wrong while adding address. Please try again.",
          context: context,
        );
      },
    );
  }

  /* ---------------- UPDATE PROFILE ---------------- */

  Future<void> updateProfile(BuildContext context) async {
    final body = {
      "name": fullName.text.trim(),
      "email": email.text.trim(),
      "address": address.text.trim(),
      "city": city.text.trim(),
      "state": state.text.trim(),
      "pinCode": pinCode.text.trim(),
    };

    loading = true;
    notifyListeners();

    _api.httpPost(
      api: API.updateProfileData,
      showLoader: true,
      parameters: body,
      success: (_) async {
        await loadProfile(
          addNewAddress: false,
          mobileNumber: mobile.text,
        );
        loading = false;
        notifyListeners();

        // Utils.toastMessage(
        //     // ignore: use_build_context_synchronously
        //     context: context,
        //     message: "Your profile is updated");

        Navigator.pop(context);
      },
      failure: (_) {
        loading = false;
        notifyListeners();
      },
    );
  }

  void resetForm() {
    fullName.clear();
    mobile.clear();
    email.clear();
    address.clear();
    addressLine2.clear();
    city.clear();
    state.clear();
    pinCode.clear();

    loading = false;

    notifyListeners();
  }

  /* ---------------- DISPOSE ---------------- */

  @override
  void dispose() {
    resetForm();
    fullName.dispose();
    mobile.dispose();
    email.dispose();
    address.dispose();
    addressLine2.dispose();
    city.dispose();
    state.dispose();
    pinCode.dispose();
    super.dispose();
  }

  void clear() {
    fullName.clear();
    mobile.clear();
    email.clear();
    address.clear();
    addressLine2.clear();
    city.clear();
    state.clear();
    pinCode.clear();
    loading = false;
    notifyListeners();
  }
}
