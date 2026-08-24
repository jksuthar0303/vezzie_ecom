import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Data/local data/prefrence.dart';
import '../module/controller/address_controller.dart';
import '../module/controller/cart_controller.dart';
import '../module/controller/home_controller.dart';
import '../module/controller/profile_controller.dart';
import '../module/controller/order_controller.dart';
import '../module/controller/payment_controller.dart';
import '../module/controller/category_controller.dart';
import '../module/controller/product_controller.dart';
import '../module/controller/coupen_controller.dart';
import '../module/login/mobile_number_screen.dart';

class LogoutHelper {
  static Future<void> logout(BuildContext context) async {
    try {
      /// 🔹 Firebase Auth logout
      await FirebaseAuth.instance.signOut();

      /// 🔹 Delete FCM token
      await FirebaseMessaging.instance.deleteToken();

      /// 🔹 Clear shared prefs
      await Pref.clearAllData();

      /// 🔹 Reset all providers
      context.read<CartController>().clear();
      context.read<AddressController>().clear();
      context.read<HomeController>().clear();
      context.read<ProfileController>().clear();
      context.read<OrderController>().clear();
      context.read<PaymentController>().reset();
      context.read<CategoryController>().clear();
      context.read<ProductController>().clear();
      context.read<CouponController>().clear();

      /// 🔹 Navigate to Login (clear stack)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const MobileNumberScreen(),
        ),
        (_) => false,
      );
    } catch (e) {
      debugPrint("Logout error: $e");
    }
  }
}
