import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/components/webview.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';
import 'package:vezzie_ecom/src/Utils/genral/util.dart';
import 'package:vezzie_ecom/src/module/home/dashboard.dart';
import 'package:vezzie_ecom/src/module/login/otp_screen.dart';

import '../../Resource/components/round_button.dart';
import 'google_auth/firebase_mobile_verfication.dart';

class MobileNumberScreen extends StatefulWidget {
  const MobileNumberScreen({
    super.key,
    this.showLoginSnackBar = false,
  });

  final bool showLoginSnackBar;

  @override
  State<MobileNumberScreen> createState() => _MobileNumberScreenState();
}

class _MobileNumberScreenState extends State<MobileNumberScreen> {
  final TextEditingController mobileNumber = TextEditingController();
  final FirebaseOTPVerification _firebaseOTPVerification =
      FirebaseOTPVerification();

  bool loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.showLoginSnackBar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginSnackBar();
      });
    }
  }

  void _showLoginSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Please login to continue"),
        backgroundColor: AppColors.buttonColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).size.height * 0.02,
        ),
      ),
    );
  }

  Future<void> sendOtp({required String phoneNumber}) async {
    setState(() => loading = true);

    _firebaseOTPVerification.verifyPhoneNumber(
      phoneNumber,
      (verificationId) {
        if (!mounted) return;

        setState(() => loading = false);

        Utils.toastMessage(
          context: context,
          message: "OTP sent to your mobile number",
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpScreen(
              mobileNumber: mobileNumber.text.trim(),
              verificationID: verificationId,
            ),
          ),
        );

        if (kDebugMode) {
          print("Verification ID: $verificationId");
        }
      },
      (errorMessage) {
        if (!mounted) return;

        setState(() => loading = false);

        Utils.flushBarErrorMessage(
          message: errorMessage,
          context: context,
        );

        if (kDebugMode) {
          print("OTP Error: $errorMessage");
        }
      },
      (message) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 16),

            /// IMAGE
            SvgPicture.asset(AppImages.loginpage),

            /// SKIP BUTTON
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * .25,
                child: RoundButton(
                  title: "Skip",
                  pinkButton: true,
                  onPress: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Dashboard(),
                      ),
                    );
                  },
                ),
              ),
            ),

            /// LOGIN TEXT
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Login",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// MOBILE INPUT
            TextFormField(
              controller: mobileNumber,
              keyboardType: TextInputType.number,
              maxLength: 10,
              enabled: !loading,
              readOnly: loading,
              cursorColor: AppColors.buttonColor,
              decoration: InputDecoration(
                counterText: "",
                hintText: "Enter Your Mobile Number",
                prefixIcon: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    "+91",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                filled: true,
                fillColor:
                    loading ? Colors.grey.shade200 : Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.buttonColor,
                    width: 1.6,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            /// GET OTP BUTTON
            SizedBox(
              width: double.infinity,
              child: RoundButton(
                title: loading ? "Sending OTP..." : "Get OTP",
                onPress: loading
                    ? null
                    : () {
                        if (mobileNumber.text.length != 10) {
                          Utils.flushBarErrorMessage(
                            message: "Mobile Number is not valid",
                            context: context,
                          );
                        } else {
                          sendOtp(
                            phoneNumber: "+91${mobileNumber.text.trim()}",
                          );
                        }
                      },
              ),
            ),

            const SizedBox(height: 60),

            /// TERMS
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyWebView(
                      title: "",
                      url: "https://vezzie.in/terms-of-use",
                    ),
                  ),
                );
              },
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Terms of Services &\nPrivacy Policy",
                  style: TextStyle(
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
