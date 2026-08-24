import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request notifications and location permissions
  static Future<void> requestPermissions() async {
    try {
      // Request location when in use and notification permissions
      Map<Permission, PermissionStatus> statuses = await [
        Permission.locationWhenInUse,
        Permission.notification,
      ].request();

      if (statuses[Permission.locationWhenInUse]?.isGranted == true) {
        debugPrint("📍 Location permission granted");
      } else {
        debugPrint("📍 Location permission denied/restricted");
      }

      if (statuses[Permission.notification]?.isGranted == true) {
        debugPrint("🔔 Notification permission granted");
      } else {
        debugPrint("🔔 Notification permission denied/restricted");
      }
    } catch (e) {
      debugPrint("Error requesting permissions: $e");
    }
  }
}
