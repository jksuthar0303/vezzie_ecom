import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'package:vezzie_ecom/src/Data/Network/network_api_services.dart';
import 'package:vezzie_ecom/src/Network connectivity/network.dart';
import 'package:vezzie_ecom/src/Data/Network/network_chnage.dart';

import 'package:vezzie_ecom/src/Utils/routes/routes.dart';
import 'package:vezzie_ecom/src/Utils/thems/theme.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/splash/splash_screen.dart';

import 'package:vezzie_ecom/src/module/controller/home_controller.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/controller/category_controller.dart';
import 'package:vezzie_ecom/src/module/controller/product_controller.dart';
import 'package:vezzie_ecom/src/module/controller/bottom_nav_controller.dart';
import 'package:vezzie_ecom/src/module/controller/coupen_controller.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';
import 'package:vezzie_ecom/src/module/controller/profile_controller.dart';
import 'package:vezzie_ecom/src/module/controller/payment_controller.dart';
import 'package:vezzie_ecom/src/module/controller/order_controller.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();

  /// Firebase init (ONLY THIS in main)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  ///  Background notification handler
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  ///  System UI
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.buttonColor,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  Network();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeController()),
        ChangeNotifierProvider(create: (_) => CartController()),
        ChangeNotifierProvider(create: (_) => CategoryController()),
        ChangeNotifierProvider(create: (_) => ProductController()),
        ChangeNotifierProvider(create: (_) => BottomNavController()),
        ChangeNotifierProvider(create: (_) => CouponController()),
        ChangeNotifierProvider(create: (_) => AddressController()..init()),
        ChangeNotifierProvider(create: (_) => ProfileController()),
        ChangeNotifierProvider(create: (_) => PaymentController()),
        ChangeNotifierProvider(create: (_) => OrderController()..init()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vezzie',
      theme: MyTheme.themeData,
      onGenerateRoute: Routes.generateRoute,
      home: NetworkChange(
        child: SplashScreen(),
      ),
    );
  }
}
