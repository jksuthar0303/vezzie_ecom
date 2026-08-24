import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';
import 'package:vezzie_ecom/src/module/home/dashboard.dart';
import 'package:vezzie_ecom/src/module/login/mobile_number_screen.dart';
import 'package:vezzie_ecom/src/service/app_update_service.dart';
import 'package:vezzie_ecom/src/service/firebase_service.dart';
import 'package:vezzie_ecom/src/service/notification_srvice.dart';
import '../Data/local data/prefrence.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    /// Splash ko thoda visible rehne do
    await Future.delayed(const Duration(milliseconds: 800));

    /// 🔔 Notification permission (RIGHT PLACE)
    await NotificationService().initNotification();
    await FirebaseApi().initNotifications();

    if (!mounted) return;

    /// 🚀 Check for App Update (Force or In-App Update)
    await AppUpdateService.checkForUpdate(context);

    if (!mounted) return;

    ///  User session check
    final token = await Pref.getToken();

    if (!mounted) return;

    if (token.isNotEmpty) {
      _routeToDashboard();
    } else {
      _routeToLogin();
    }
  }

  void _routeToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const MobileNumberScreen(),
      ),
    );
  }

  void _routeToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const Dashboard(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Image.asset(
                AppImages.logo,
                width: MediaQuery.of(context).size.width * .8,
              ),
            ),
          ),
          Image.asset(AppImages.splashBottom),
        ],
      ),
    );
  }
}
