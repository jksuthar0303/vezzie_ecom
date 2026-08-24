import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';

const String _googleMapsApiKey = "AIzaSyBVlRP7e6a2qfmFImLq7mLM5k3OH3urbsY";

class MapLocationResult {
  final double latitude;
  final double longitude;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String pinCode;
  final String fullFormattedAddress;

  MapLocationResult({
    required this.latitude,
    required this.longitude,
    required this.addressLine1,
    this.addressLine2 = '',
    required this.city,
    required this.state,
    required this.pinCode,
    required this.fullFormattedAddress,
  });
}

class SelectFromMapScreen extends StatefulWidget {
  const SelectFromMapScreen({
    super.key,
    this.initialLat,
    this.initialLng,
  });

  final double? initialLat;
  final double? initialLng;

  @override
  State<SelectFromMapScreen> createState() => _SelectFromMapScreenState();
}

class _SelectFromMapScreenState extends State<SelectFromMapScreen> {
  GoogleMapController? _mapController;

  late LatLng _currentPosition;
  bool _isLoadingAddress = false;
  bool _isSearching = false;

  String _addressLine1 = "";
  String _addressLine2 = "";
  String _city = "";
  String _state = "";
  String _pinCode = "";
  String _formattedAddress = "Fetching location details...";

  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  List<dynamic> _searchResults = [];
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    double lat = widget.initialLat ?? 28.0229;
    double lng = widget.initialLng ?? 73.3119;
    _currentPosition = LatLng(lat, lng);

    _initDefaultLocation();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounceTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initDefaultLocation() async {
    if (widget.initialLat != null && widget.initialLng != null) {
      _reverseGeocode(_currentPosition.latitude, _currentPosition.longitude);
      return;
    }

    // Try reading saved coordinates from Prefs
    double? prefLat = await Pref.getLatitude();
    double? prefLng = await Pref.getLongitude();

    if (prefLat != null && prefLng != null && prefLat != 0.0 && prefLng != 0.0) {
      setState(() {
        _currentPosition = LatLng(prefLat, prefLng);
      });
      _moveCamera(_currentPosition);
      _reverseGeocode(prefLat, prefLng);
    } else {
      // Get current GPS position
      _goToCurrentLocation();
    }
  }

  Future<void> _goToCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );
      LatLng userLocation = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentPosition = userLocation;
      });
      _moveCamera(userLocation);
      _reverseGeocode(position.latitude, position.longitude);
    } catch (e) {
      debugPrint("Error fetching current position: $e");
      _reverseGeocode(_currentPosition.latitude, _currentPosition.longitude);
    }
  }

  void _moveCamera(LatLng location) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(location, 16.5),
    );
  }

  // ---------------- REVERSE GEOCODING ----------------

  Future<void> _reverseGeocode(double lat, double lng) async {
    if (!mounted) return;
    setState(() {
      _isLoadingAddress = true;
    });

    try {
      // 1. Try Native geocoding plugin first
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        String street = place.street ?? place.subLocality ?? place.name ?? "";
        String subLocality = place.subLocality ?? place.thoroughfare ?? "";
        String locality = place.locality ?? place.subAdministrativeArea ?? "";
        String adminArea = place.administrativeArea ?? "";
        String postalCode = place.postalCode ?? "";

        String line1 = street.isNotEmpty ? street : subLocality;
        String line2 = (street.isNotEmpty && subLocality.isNotEmpty && street != subLocality)
            ? subLocality
            : "";

        setState(() {
          _addressLine1 = line1;
          _addressLine2 = line2;
          _city = locality;
          _state = adminArea;
          _pinCode = postalCode;

          List<String> addressParts = [
            if (line1.isNotEmpty) line1,
            if (line2.isNotEmpty) line2,
            if (locality.isNotEmpty) locality,
            if (adminArea.isNotEmpty) adminArea,
            if (postalCode.isNotEmpty) postalCode,
          ];

          _formattedAddress = addressParts.isNotEmpty
              ? addressParts.join(", ")
              : "$lat, $lng";
          _isLoadingAddress = false;
        });
        return;
      }
    } catch (e) {
      debugPrint("Geocoding plugin error, attempting Google API fallback: $e");
    }

    // 2. Fallback to Google Geocoding API
    try {
      final url = Uri.parse(
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$_googleMapsApiKey");
      final response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final result = data['results'][0];
          String formatted = result['formatted_address'] ?? "";
          
          String street = "";
          String city = "";
          String state = "";
          String pin = "";

          for (var component in result['address_components']) {
            List types = component['types'];
            if (types.contains('route') || types.contains('sublocality_level_1') || types.contains('neighborhood')) {
              if (street.isEmpty) street = component['long_name'];
            } else if (types.contains('locality')) {
              city = component['long_name'];
            } else if (types.contains('administrative_area_level_1')) {
              state = component['long_name'];
            } else if (types.contains('postal_code')) {
              pin = component['long_name'];
            }
          }

          if (mounted) {
            setState(() {
              _addressLine1 = street.isNotEmpty ? street : formatted.split(',').first;
              _city = city;
              _state = state;
              _pinCode = pin;
              _formattedAddress = formatted;
              _isLoadingAddress = false;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint("Google Geocoding API error: $e");
    }

    if (mounted) {
      setState(() {
        _addressLine1 = "Selected Location";
        _formattedAddress = "Lat: ${lat.toStringAsFixed(5)}, Lng: ${lng.toStringAsFixed(5)}";
        _isLoadingAddress = false;
      });
    }
  }

  // ---------------- PLACES SEARCH AUTOCOMPLETE ----------------

  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (query.trim().length >= 3) {
        _searchPlaces(query.trim());
      } else {
        setState(() {
          _searchResults = [];
          _showSuggestions = false;
        });
      }
    });
  }

  Future<void> _searchPlaces(String query) async {
    setState(() {
      _isSearching = true;
    });

    try {
      final url = Uri.parse(
          "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${Uri.encodeComponent(query)}&key=$_googleMapsApiKey");
      final response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' || data['status'] == 'ZERO_RESULTS') {
          setState(() {
            _searchResults = data['predictions'] ?? [];
            _showSuggestions = _searchResults.isNotEmpty;
          });
        }
      }
    } catch (e) {
      debugPrint("Error searching places: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _selectPlace(String placeId, String description) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _showSuggestions = false;
      _searchCtrl.text = description;
      _isLoadingAddress = true;
    });

    try {
      final url = Uri.parse(
          "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry,address_components,formatted_address&key=$_googleMapsApiKey");
      final response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final result = data['result'];
          final location = result['geometry']['location'];
          double lat = (location['lat'] as num).toDouble();
          double lng = (location['lng'] as num).toDouble();

          LatLng newPos = LatLng(lat, lng);
          setState(() {
            _currentPosition = newPos;
          });
          _moveCamera(newPos);
          _reverseGeocode(lat, lng);
        }
      }
    } catch (e) {
      debugPrint("Error fetching place details: $e");
      setState(() => _isLoadingAddress = false);
    }
  }

  void _onConfirmLocation() {
    final result = MapLocationResult(
      latitude: _currentPosition.latitude,
      longitude: _currentPosition.longitude,
      addressLine1: _addressLine1,
      addressLine2: _addressLine2,
      city: _city,
      state: _state,
      pinCode: _pinCode,
      fullFormattedAddress: _formattedAddress,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. FULLSCREEN GOOGLE MAP
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 16.5,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false, // We'll render custom button
            zoomControlsEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onCameraMove: (CameraPosition position) {
              _currentPosition = position.target;
            },
            onCameraIdle: () {
              _reverseGeocode(
                _currentPosition.latitude,
                _currentPosition.longitude,
              );
            },
          ),

          // 2. CENTER PIN MARKER OVERLAY
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 38.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Set location here",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.location_on,
                    size: 48,
                    color: AppColors.buttonColor,
                  ),
                ],
              ),
            ),
          ),

          // 3. TOP SEARCH & APP BAR OVERLAY
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      // Back Button
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: const Icon(Icons.arrow_back, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Search Input Box
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: "Search location, area, landmark...",
                              hintStyle: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(Icons.search, color: Colors.grey),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 20),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        setState(() {
                                          _searchResults = [];
                                          _showSuggestions = false;
                                        });
                                      },
                                    )
                                  : (_isSearching
                                      ? const Padding(
                                          padding: EdgeInsets.all(12.0),
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                        )
                                      : null),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Search Suggestions List
                  if (_showSuggestions && _searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8, left: 56),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = _searchResults[index];
                          final description = item['description'] ?? '';
                          final placeId = item['place_id'] ?? '';

                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.location_on_outlined, color: Colors.grey),
                            title: Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                            onTap: () => _selectPlace(placeId, description),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 4. MY LOCATION FAB
          Positioned(
            right: 16,
            bottom: 215,
            child: FloatingActionButton(
              heroTag: 'my_location_btn',
              backgroundColor: Colors.white,
              onPressed: _goToCurrentLocation,
              child: const Icon(
                Icons.my_location,
                color: Colors.black87,
              ),
            ),
          ),

          // 5. BOTTOM ADDRESS CARD & CONFIRM BUTTON
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.buttonColor.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on,
                          color: AppColors.buttonColor,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _addressLine1.isNotEmpty ? _addressLine1 : "Selected Location",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            _isLoadingAddress
                                ? Row(
                                    children: [
                                      SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.buttonColor,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        "Fetching address...",
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    _formattedAddress,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Confirm Location Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoadingAddress ? null : _onConfirmLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Confirm Location",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
