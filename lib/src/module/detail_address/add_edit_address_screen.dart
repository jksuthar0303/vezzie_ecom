import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';
import 'package:vezzie_ecom/src/module/detail_address/model/address_list_model.dart';
import 'package:vezzie_ecom/src/module/detail_address/select_from_map_screen.dart';

class AddEditAddressScreen extends StatefulWidget {
  const AddEditAddressScreen({
    super.key,
    this.address,
  });

  /// Pass an existing [Address] to edit; leave null to add a new address.
  final Address? address;

  bool get isEditing => address != null;

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _addressLine1Ctrl;
  late final TextEditingController _addressLine2Ctrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pinCodeCtrl;

  double? _lat;
  double? _lng;
  bool _isDetectingLocation = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _nameCtrl = TextEditingController(text: a?.name ?? '');
    _mobileCtrl =
        TextEditingController(text: a != null ? a.mobile.toString() : '');
    _addressLine1Ctrl = TextEditingController(text: a?.addressLineOne ?? '');
    _addressLine2Ctrl = TextEditingController(text: a?.addressLineTwo ?? '');
    _cityCtrl = TextEditingController(text: a?.city ?? '');
    _stateCtrl = TextEditingController(text: a?.state ?? '');
    _pinCodeCtrl = TextEditingController(text: a?.pinCode ?? '');
    _lat = a?.lat;
    _lng = a?.lng;

    // Listen to text changes to update button enabled state
    _nameCtrl.addListener(_onFieldChanged);
    _mobileCtrl.addListener(_onFieldChanged);
    _addressLine1Ctrl.addListener(_onFieldChanged);
    _cityCtrl.addListener(_onFieldChanged);
    _stateCtrl.addListener(_onFieldChanged);
    _pinCodeCtrl.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    setState(() {}); // Rebuild to update button enabled state
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_onFieldChanged);
    _mobileCtrl.removeListener(_onFieldChanged);
    _addressLine1Ctrl.removeListener(_onFieldChanged);
    _cityCtrl.removeListener(_onFieldChanged);
    _stateCtrl.removeListener(_onFieldChanged);
    _pinCodeCtrl.removeListener(_onFieldChanged);
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _addressLine1Ctrl.dispose();
    _addressLine2Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCodeCtrl.dispose();
    super.dispose();
  }

  /// Returns true if all required fields are filled and lat/lng are set.
  bool get _isFormComplete {
    return _nameCtrl.text.trim().isNotEmpty &&
        _mobileCtrl.text.trim().length == 10 &&
        _addressLine1Ctrl.text.trim().isNotEmpty &&
        _cityCtrl.text.trim().isNotEmpty &&
        _stateCtrl.text.trim().isNotEmpty &&
        _pinCodeCtrl.text.trim().length == 6 &&
        _lat != null &&
        _lng != null;
  }

  // ──────────────── GPS ────────────────

  Future<void> _detectCurrentLocation() async {
    setState(() => _isDetectingLocation = true);

    try {
      PermissionStatus status = await Permission.locationWhenInUse.request();
      if (!status.isGranted) {
        if (status.isPermanentlyDenied) {
          openAppSettings();
        } else {
          _showSnack("Location permission denied.");
        }
        return;
      }

      bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        _showSnack("Please enable GPS / device location.");
        await Geolocator.openLocationSettings();
        return;
      }

      Position position;
      try {
        position = await Geolocator.getCurrentPosition(
          // ignore: deprecated_member_use
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 8),
        );
      } catch (e) {
        debugPrint("GPS timed out: $e");
        _showSnack("Could not detect location. Please try again.");
        return;
      }

      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
      });

      // Auto-fill city, state, address from reverse geocoding
      await _reverseGeocode(position.latitude, position.longitude);

      _showSnack("Location detected successfully! ✓");
    } catch (e) {
      debugPrint("Location detection error: $e");
      _showSnack("Error detecting location.");
    } finally {
      if (mounted) setState(() => _isDetectingLocation = false);
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final url = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1",
      );
      final response = await http.get(url, headers: {
        "User-Agent": "VezzieEcomApp/1.0",
      }).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];
        if (address != null) {
          final suburb = address['suburb'] ??
              address['neighbourhood'] ??
              address['road'] ??
              "";
          final city = address['city'] ??
              address['town'] ??
              address['village'] ??
              address['county'] ??
              "";
          final state = address['state'] ?? "";
          final pinCode = address['postcode'] ?? "";

          if (mounted) {
            setState(() {
              // Auto-fill address line 1 if empty
              if (_addressLine1Ctrl.text.trim().isEmpty &&
                  suburb.toString().isNotEmpty) {
                _addressLine1Ctrl.text = suburb.toString();
              }
              // Auto-fill city if empty
              if (_cityCtrl.text.trim().isEmpty && city.toString().isNotEmpty) {
                _cityCtrl.text = city.toString();
              }
              // Auto-fill state if empty
              if (_stateCtrl.text.trim().isEmpty &&
                  state.toString().isNotEmpty) {
                _stateCtrl.text = state.toString();
              }
              // Auto-fill pin code if empty
              if (_pinCodeCtrl.text.trim().isEmpty &&
                  pinCode.toString().isNotEmpty) {
                _pinCodeCtrl.text = pinCode.toString();
              }
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Reverse geocoding error: $e");
    }
  }

  // ──────────────── SUBMIT ────────────────

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final body = {
      "name": _nameCtrl.text.trim(),
      "mobile": int.parse(_mobileCtrl.text.trim()),
      "addressLineOne": _addressLine1Ctrl.text.trim(),
      "addressLineTwo": _addressLine2Ctrl.text.trim(),
      "city": _cityCtrl.text.trim(),
      "state": _stateCtrl.text.trim(),
      "pinCode": _pinCodeCtrl.text.trim(),
      "lat": _lat,
      "lng": _lng,
    };

    final addressCtrl = context.read<AddressController>();

    if (widget.isEditing) {
      await addressCtrl.editAddress(
        addressId: widget.address!.id,
        body: body,
        onSuccess: () {
          _showSnack("Address updated successfully!");
          if (mounted) Navigator.pop(context, true);
        },
        onFailure: (msg) {
          _showSnack(msg);
          if (mounted) setState(() => _isSaving = false);
        },
      );
    } else {
      await addressCtrl.addAddress(
        body: body,
        onSuccess: () {
          _showSnack("Address added successfully!");
          if (mounted) Navigator.pop(context, true);
        },
        onFailure: (msg) {
          _showSnack(msg);
          if (mounted) setState(() => _isSaving = false);
        },
      );
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ──────────────── UI ────────────────

  @override
  Widget build(BuildContext context) {
    final bool hasLocation = _lat != null && _lng != null;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: AppColors.buttonColor,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: AppColors.buttonColor,
          statusBarIconBrightness: Brightness.light,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.isEditing ? "Edit Address" : "Add New Address",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Detect Current Location Button ──
              _buildLocationDetectSection(hasLocation),
              const SizedBox(height: 20),

              // ── Form Fields ──
              _buildField(
                controller: _nameCtrl,
                label: "Full Name",
                icon: Icons.person_outline,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Name is required" : null,
              ),
              _buildField(
                controller: _mobileCtrl,
                label: "Mobile Number",
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return "Mobile is required";
                  if (v.trim().length != 10) return "Must be exactly 10 digits";
                  return null;
                },
              ),
              _buildField(
                controller: _addressLine1Ctrl,
                label: "Address & Landmark",
                icon: Icons.home_outlined,
                validator: (v) => v == null || v.trim().isEmpty
                    ? "Address is required"
                    : null,
              ),
              _buildField(
                controller: _addressLine2Ctrl,
                label: "Address Line 2 (optional)",
                icon: Icons.location_on_outlined,
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      controller: _cityCtrl,
                      label: "City",
                      icon: Icons.location_city_outlined,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildField(
                      controller: _stateCtrl,
                      label: "State",
                      icon: Icons.map_outlined,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? "Required" : null,
                    ),
                  ),
                ],
              ),
              _buildField(
                controller: _pinCodeCtrl,
                label: "Pin Code",
                icon: Icons.pin_drop_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Pin code required";
                  if (v.trim().length != 6) return "Must be 6 digits";
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // ── Submit Button (disabled until all fields + lat/lng are set) ──
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (_isFormComplete && !_isSaving) ? _onSubmit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonColor,
                    disabledBackgroundColor:
                        AppColors.buttonColor.withOpacity(0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.isEditing ? "Update Address" : "Save Address",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openMapPicker() async {
    final MapLocationResult? result = await Navigator.push<MapLocationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => SelectFromMapScreen(
          initialLat: _lat,
          initialLng: _lng,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _lat = result.latitude;
        _lng = result.longitude;
        _addressLine1Ctrl.text = result.addressLine1;
        if (result.addressLine2.isNotEmpty) {
          _addressLine2Ctrl.text = result.addressLine2;
        }
        if (result.city.isNotEmpty) {
          _cityCtrl.text = result.city;
        }
        if (result.state.isNotEmpty) {
          _stateCtrl.text = result.state;
        }
        if (result.pinCode.isNotEmpty) {
          _pinCodeCtrl.text = result.pinCode;
        }
      });
      _showSnack("Location selected from map! ✓");
    }
  }

  Widget _buildLocationDetectSection(bool hasLocation) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasLocation
            ? Colors.green.shade50
            : AppColors.buttonColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasLocation
              ? Colors.green.shade300
              : AppColors.buttonColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasLocation ? Icons.check_circle : Icons.gps_fixed,
                color: hasLocation ? Colors.green : AppColors.buttonColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasLocation
                      ? "Location set successfully"
                      : "Location not set — pick from map or detect GPS",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: hasLocation
                        ? Colors.green.shade700
                        : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 1. Select from Map Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _openMapPicker,
              icon: const Icon(
                Icons.map_rounded,
                size: 20,
                color: Colors.white,
              ),
              label: const Text(
                "Select from Map",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 2. Detect Current Location (GPS) Button
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton.icon(
              onPressed: _isDetectingLocation ? null : _detectCurrentLocation,
              icon: _isDetectingLocation
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.buttonColor,
                      ),
                    )
                  : const Icon(
                      Icons.my_location,
                      size: 18,
                      color: AppColors.buttonColor,
                    ),
              label: Text(
                _isDetectingLocation
                    ? "Detecting..."
                    : "Use Current GPS Location",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.buttonColor,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.buttonColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        cursorColor: AppColors.buttonColor,
        validator: validator,
        decoration: InputDecoration(
          hintText: label,
          prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade500),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.buttonColor, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
