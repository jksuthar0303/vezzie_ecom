import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/detail_address/list_of_address.dart';

class NotServiceableDialog extends StatelessWidget {
  const NotServiceableDialog({super.key});

  /// Static method to show the dialog
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false, // User must choose to change location
      builder: (_) => const NotServiceableDialog(),
    );
  }

  void _changeLocation(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.push(
        MaterialPageRoute(builder: (_) => const AddressList()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 8,
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Custom overlapping pin + close 'X' icon
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.location_on,
                  size: 90,
                  color: AppColors.buttonColor.withOpacity(0.9), // Purple theme color
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // Title
            const Text(
              "This service is not available\nin your current location",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E2E2E),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 14),
            // Subtitle
            const Text(
              "We are not delivering in this area right now.\nPlease change your location to\ncontinue shopping.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            // Change your location Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _changeLocation(context),
                icon: const Icon(
                  Icons.location_searching,
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text(
                  "Change your location",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
