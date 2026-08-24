import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' hide ServiceStatus;
import 'package:geolocator/geolocator.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';

class LocationPermissionDialog extends StatefulWidget {
  const LocationPermissionDialog({super.key});

  /// Static method to show the dialog
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false, // User must choose an option
      builder: (_) => const LocationPermissionDialog(),
    );
  }

  @override
  State<LocationPermissionDialog> createState() =>
      _LocationPermissionDialogState();
}

class _LocationPermissionDialogState extends State<LocationPermissionDialog>
    with WidgetsBindingObserver {
  Timer? _timer;
  StreamSubscription<ServiceStatus>? _serviceStatusSubscription;
  bool _isChecking = false;
  bool _isPopping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _listenToGpsServiceStatus();
    _startLocationCheckTimer();
    // Immediate check on open
    _checkAndAutoEnableLocation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _serviceStatusSubscription?.cancel();
    super.dispose();
  }

  void _listenToGpsServiceStatus() {
    try {
      _serviceStatusSubscription = Geolocator.getServiceStatusStream().listen(
        (ServiceStatus status) {
          if (status == ServiceStatus.enabled) {
            _checkAndAutoEnableLocation();
          }
        },
        onError: (e) {
          debugPrint("Service status stream error: $e");
        },
      );
    } catch (e) {
      debugPrint("Could not setup service status listener: $e");
    }
  }

  void _safePop(BuildContext context, bool result) {
    if (_isPopping || !mounted) return;
    _isPopping = true;
    _timer?.cancel();
    _serviceStatusSubscription?.cancel();
    Navigator.of(context).pop(result);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAndAutoEnableLocation();
    }
  }

  void _startLocationCheckTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      await _checkAndAutoEnableLocation();
    });
  }

  Future<void> _checkAndAutoEnableLocation() async {
    if (_isChecking || _isPopping || !mounted) return;
    _isChecking = true;
    try {
      bool hasPermission = await Permission.locationWhenInUse.isGranted ||
          await Permission.location.isGranted;
      bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();

      if (hasPermission && isServiceEnabled) {
        _timer?.cancel();
        if (_isPopping || !mounted) return;

        Position? position;
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 4),
          );
        } catch (_) {
          position = await Geolocator.getLastKnownPosition();
        }

        if (position != null) {
          await Pref.setLatitude(position.latitude);
          await Pref.setLongitude(position.longitude);
        }

        if (mounted && !_isPopping) {
          _safePop(context, true);
        }
      }
    } catch (e) {
      debugPrint("Error in auto location detection: $e");
    } finally {
      _isChecking = false;
    }
  }

  Future<void> _enableLocation(BuildContext context) async {
    if (_isPopping) return;
    try {
      // 1. Request location permission
      PermissionStatus status = await Permission.locationWhenInUse.request();
      if (_isPopping || !mounted) return;

      if (status.isGranted) {
        // 2. Check if GPS / Location services are enabled
        bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!isServiceEnabled) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Please enable GPS/device location settings."),
              ),
            );
          }
          await Geolocator.openLocationSettings();
          return;
        }

        // 3. Get current coordinates safely
        Position? position;
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
        } catch (e) {
          debugPrint("Failed to get current position: $e");
          position = await Geolocator.getLastKnownPosition();
        }
        if (_isPopping || !mounted) return;

        // 4. Save to preferences
        if (position != null) {
          await Pref.setLatitude(position.latitude);
          await Pref.setLongitude(position.longitude);
        }

        // 5. Close dialog returning true safely
        if (mounted && !_isPopping) {
          _safePop(context, true);
        }
      } else if (status.isPermanentlyDenied) {
        // Redirect to App Settings if permanently denied
        openAppSettings();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Location permission was denied."),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Error enabling location: $e");
    }
  }

  void _selectManually(BuildContext context) {
    _safePop(context, false);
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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Outlined location pin icon with a red diagonal line
            Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 90,
                  color: Color(0xFF2E2E2E),
                ),
                Transform.rotate(
                  angle: -0.6,
                  child: Container(
                    width: 5,
                    height: 95,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Title
            const Text(
              "Location permission\nnot enabled",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E2E2E),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            // Subtitle
            const Text(
              "Please enable location permission\nfor a better delivery experience",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            // Enable Location Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => _enableLocation(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Enable device location",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Select Location Manually Button
            TextButton(
              onPressed: () => _selectManually(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.buttonColor,
              ),
              child: const Text(
                "Select location manually",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
