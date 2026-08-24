import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/const/api.dart';

class AppUpdateService {
  /// HomeScreen ya SplashScreen par call karne ke liye main function
  static Future<void> checkForUpdate(BuildContext context) async {
    try {
      // 1. Current App Info (pubspec.yaml ka version & build number)
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      int currentBuildNumber = int.tryParse(packageInfo.buildNumber) ?? 1;
      String currentVersionName = packageInfo.version;
      String platform = Platform.isIOS ? 'ios' : 'android';

      debugPrint("🔍 [AppUpdateService] Platform: $platform | Version: $currentVersionName (Build: $currentBuildNumber)");

      // 2. Backend Check Update API Call
      final url = Uri.parse('${API.checkUpdate}?platform=$platform&build_number=$currentBuildNumber');
      debugPrint("🔍 [AppUpdateService] Calling URL: $url");
      
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      debugPrint("🔍 [AppUpdateService] Response code: ${response.statusCode} | Body: ${response.body}");

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        if (resData['success'] == true && resData['data'] != null) {
          final data = resData['data'];

          bool isUpdateAvailable = data['isUpdateAvailable'] ?? false;
          bool isForceUpdate = data['isForceUpdate'] ?? false;
          String latestVersion = data['latestVersion']?.toString() ?? '';
          String updateUrl = data['updateUrl']?.toString() ?? '';
          String message = data['message']?.toString() ?? 'A new version of Vezzie is available. Please update to continue.';

          // 3. Agar update available hai, toh Update Dialog dikhayein
          if (isUpdateAvailable && context.mounted) {
            debugPrint("🚨 [AppUpdateService] Showing Update Dialog (Force: $isForceUpdate)");
            await _showUpdateDialog(
              context: context,
              isForceUpdate: isForceUpdate,
              latestVersion: latestVersion,
              updateUrl: updateUrl,
              message: message,
            );
          }
        }
      }
    } catch (e) {
      debugPrint("⚠️ [AppUpdateService] Error: $e");
    }
  }

  /// Modern Non-Dismissible Update Dialog UI
  static Future<void> _showUpdateDialog({
    required BuildContext context,
    required bool isForceUpdate,
    required String latestVersion,
    required String updateUrl,
    required String message,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: !isForceUpdate, // Force update me bahar touch karne par close nahi hoga
      builder: (BuildContext dialogContext) {
        return PopScope(
          canPop: !isForceUpdate, // Force update me Android back button disable
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 10,
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: isForceUpdate ? Colors.red.withOpacity(0.1) : AppColors.buttonColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isForceUpdate ? Icons.system_security_update_rounded : Icons.system_update_rounded,
                      size: 38,
                      color: isForceUpdate ? Colors.red : AppColors.buttonColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    isForceUpdate ? "Update Required!" : "New Update Available!",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),

                  // Version Tag
                  if (latestVersion.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Version $latestVersion",
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
                      ),
                    ),
                  const SizedBox(height: 14),

                  // Description Message
                  Text(
                    message,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      // "Later" button sirf tab dikhega jab optional update ho
                      if (!isForceUpdate) ...[
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(color: Colors.grey.shade400),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text(
                              "Later",
                              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],

                      // "Update Now" Button
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonColor, // Vezzie theme color
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            await _launchAppStore(updateUrl);
                          },
                          child: const Text(
                            "Update Now",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Play Store / App Store Open karne ka logic
  static Future<void> _launchAppStore(String urlString) async {
    if (urlString.isEmpty) return;

    try {
      final Uri uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, // Native Store App me open karega
        );
      } else {
        debugPrint("Could not launch $urlString");
      }
    } catch (e) {
      debugPrint("Error launching store: $e");
    }
  }
}
