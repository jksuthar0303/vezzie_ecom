import 'package:flutter/material.dart';
import '../Data/local data/prefrence.dart';
import '../module/login/mobile_number_screen.dart';

Future<bool> checkAuthAndProceed(BuildContext context) async {
  final token = await Pref.getToken();

  if (token.isNotEmpty) {
    return true;
  }

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => const MobileNumberScreen(
        showLoginSnackBar: true,
      ),
    ),
  );

  return false;
}
