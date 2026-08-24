import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';
import 'package:vezzie_ecom/src/service/notification_srvice.dart';

class FirebaseApi {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    /// Token
    final token = await _messaging.getToken();
    debugPrint("🔥 FCM TOKEN: $token");

    if (token != null) {
      await Pref.setFcmToken(token: token);
    }

    /// Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        NotificationService().showNotification(
          title: message.notification!.title,
          body: message.notification!.body,
        );
      }
    });
  }
}
