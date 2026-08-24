// ignore_for_file: must_be_immutable

import 'dart:async';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../Data/Network/base_api_services.dart';
import '../../Data/Network/network_api_services.dart';
import '../../Data/local data/prefrence.dart';
import '../../Resource/color/colors.dart';
import '../../Resource/components/auth_popup.dart';
import '../../Resource/components/round_button.dart';
import '../../Resource/const/api.dart';
import '../../Utils/genral/util.dart';
import '../home/dashboard.dart';
import 'google_auth/firebase_mobile_verfication.dart';

class OtpScreen extends StatefulWidget {
  final String mobileNumber;
  final String verificationID;

  const OtpScreen({
    super.key,
    required this.mobileNumber,
    required this.verificationID,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final BaseAPiServices _apiServices = NetworkApiService();
  final FirebaseOTPVerification _firebaseOTPVerification =
      FirebaseOTPVerification();

  final TextEditingController otpController = TextEditingController();
  final StreamController<ErrorAnimationType> errorController =
      StreamController<ErrorAnimationType>();

  String currentOtp = "";
  bool isVerifying = false;

  @override
  void dispose() {
    otpController.dispose();
    errorController.close();
    super.dispose();
  }

  /// 🔐 REGISTER / LOGIN
  Future<void> registerOrLoginUser() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();

      final body = {
        "mobile": widget.mobileNumber,
        "fcmId": fcmToken,
      };

      _apiServices.httpPost(
        api: API.loginOrRegister,
        showLoader: false, //
        parameters: body,
        success: (response) async {
          await Pref.setToken(token: response["token"]);

          final rawData = Jwt.parseJwt(response["token"]);
          Pref.setUserID(token: rawData["_id"]);

          if (!mounted) return;

          setState(() => isVerifying = false);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const Dashboard()),
          );
        },
        failure: (error) {
          if (mounted) setState(() => isVerifying = false);

          Utils.flushBarErrorMessage(
            message: "Something went wrong. Please try again.",
            context: context,
          );
        },
      );
    } catch (e) {
      if (mounted) setState(() => isVerifying = false);
      log("Login error: $e");
    }
  }

  /// 🔙 BACK PRESS CONTROL
  Future<bool> _onBackPressed() async {
    if (isVerifying) return false;

    showCupertinoDialog(
      context: context,
      builder: (_) => AccountRequiredPopup(
        mainContext: context,
        showCancel: true,
        title: "Alert!",
        body: "Are you sure you want to go back and resend OTP?",
        onPressed: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onBackPressed,
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            centerTitle: true,
            title: const Text(
              "Verify OTP",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.buttonColor,
          ),
          body: Stack(
            children: [
              _mainUI(),
              if (isVerifying)
                Container(
                  color: Colors.black.withOpacity(0.35),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.buttonColor,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Verifying...",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🧱 MAIN UI
  Widget _mainUI() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          const Text(
            "Verify Phone Number",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            "Enter the 6-digit OTP sent to",
            style: TextStyle(fontSize: 15, color: Colors.grey),
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              Text(
                "+91 ${widget.mobileNumber}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: isVerifying ? null : () => Navigator.pop(context),
                child: const Text(
                  "Change",
                  style: TextStyle(
                    color: AppColors.pink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          /// 🔢 OTP FIELD
          PinCodeTextField(
            appContext: context,
            length: 6,
            controller: otpController,
            keyboardType: TextInputType.number,
            autoFocus: true,
            enableActiveFill: true,
            cursorColor: AppColors.buttonColor,
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(12),
              fieldHeight: 55,
              fieldWidth: 45,
              inactiveColor: Colors.grey.shade300,
              inactiveFillColor: Colors.grey.shade100,
              selectedColor: AppColors.buttonColor,
              selectedFillColor: Colors.white,
              activeColor: AppColors.buttonColor,
              activeFillColor: Colors.white,
            ),
            animationType: AnimationType.scale,
            animationDuration: const Duration(milliseconds: 200),
            errorAnimationController: errorController,
            onChanged: (value) => currentOtp = value,
            onCompleted: (value) => currentOtp = value,
            beforeTextPaste: (text) => true,
          ),

          const Spacer(),

          /// VERIFY BUTTON
          RoundButton(
            title: isVerifying ? "Verifying..." : "Verify & Continue",
            onPress: isVerifying
                ? null
                : () {
                    if (currentOtp.length != 6) {
                      errorController.add(ErrorAnimationType.shake);
                      Utils.flushBarErrorMessage(
                        message: "Please enter valid OTP",
                        context: context,
                      );
                      return;
                    }

                    setState(() => isVerifying = true);

                    _firebaseOTPVerification.signInWithOTP(
                      currentOtp,
                      widget.verificationID,
                      registerOrLoginUser,
                      (errorMessage) {
                        if (mounted) setState(() => isVerifying = false);

                        Utils.flushBarErrorMessage(
                          message: "Invalid OTP",
                          context: context,
                        );
                      },
                    );
                  },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
