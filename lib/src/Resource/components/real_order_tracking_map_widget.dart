import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';

const String _googleApiKey = "AIzaSyBVlRP7e6a2qfmFImLq7mLM5k3OH3urbsY";
const double _storeLat = 28.02667;
const double _storeLng = 73.299946;

class RealOrderTrackingMapWidget extends StatefulWidget {
  const RealOrderTrackingMapWidget({
    super.key,
    this.deliveryLat,
    this.deliveryLng,
    this.height = 240,
  });

  final double? deliveryLat;
  final double? deliveryLng;
  final double height;

  @override
  State<RealOrderTrackingMapWidget> createState() => _RealOrderTrackingMapWidgetState();
}

class _RealOrderTrackingMapWidgetState extends State<RealOrderTrackingMapWidget> {
  GoogleMapController? _mapController;

  late LatLng _storeLocation;
  late LatLng _deliveryLocation;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  bool _isLoadingRoute = true;

  @override
  void initState() {
    super.initState();
    _storeLocation = const LatLng(_storeLat, _storeLng);

    double dLat = widget.deliveryLat ?? 28.0229;
    double dLng = widget.deliveryLng ?? 73.3119;
    _deliveryLocation = LatLng(dLat, dLng);

    _initLocationsAndRoute();
  }

  Future<void> _initLocationsAndRoute() async {
    // If delivery coords were not passed, attempt to read active location from Prefs
    if (widget.deliveryLat == null || widget.deliveryLng == null) {
      double? pLat = await Pref.getLatitude();
      double? pLng = await Pref.getLongitude();
      if (pLat != null && pLng != null && pLat != 0.0 && pLng != 0.0) {
        _deliveryLocation = LatLng(pLat, pLng);
      }
    }

    await _setupMarkers();
    await _fetchDirectionsRoute();
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon({
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    double size = 96,
  }) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);

    // Background Shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(Offset(size / 2, size / 2 + 2), size / 2 - 6, shadowPaint);

    // Background Circle
    final Paint bgPaint = Paint()..color = backgroundColor;
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 6, bgPaint);

    // White inner border for rider icon if bg is white
    if (backgroundColor == Colors.white) {
      final Paint borderPaint = Paint()
        ..color = AppColors.buttonColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(Offset(size / 2, size / 2), size / 2 - 6, borderPaint);
    }

    // Draw Icon
    TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size * 0.45,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: iconColor,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );

    final ui.Image image = await pictureRecorder.endRecording().toImage(size.toInt(), size.toInt());
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<void> _setupMarkers({List<LatLng>? routePoints}) async {
    try {
      BitmapDescriptor storeIcon = await _createCustomMarkerIcon(
        icon: Icons.store,
        backgroundColor: Colors.green,
        iconColor: Colors.white,
      );

      BitmapDescriptor deliveryIcon = await _createCustomMarkerIcon(
        icon: Icons.location_on,
        backgroundColor: AppColors.pink,
        iconColor: Colors.white,
      );

      BitmapDescriptor riderIcon = await _createCustomMarkerIcon(
        icon: Icons.delivery_dining,
        backgroundColor: Colors.white,
        iconColor: AppColors.buttonColor,
      );

      // Midpoint position for rider icon along route
      LatLng riderPos;
      if (routePoints != null && routePoints.isNotEmpty) {
        riderPos = routePoints[routePoints.length ~/ 2];
      } else {
        riderPos = LatLng(
          (_storeLocation.latitude + _deliveryLocation.latitude) / 2,
          (_storeLocation.longitude + _deliveryLocation.longitude) / 2,
        );
      }

      if (!mounted) return;

      setState(() {
        _markers.clear();

        // 1. Store Marker (Icons.store)
        _markers.add(
          Marker(
            markerId: const MarkerId('vezzie_store'),
            position: _storeLocation,
            icon: storeIcon,
            infoWindow: const InfoWindow(
              title: "Vezzie Store",
              snippet: "Order Pickup Point",
            ),
          ),
        );

        // 2. Rider Marker (Icons.delivery_dining)
        _markers.add(
          Marker(
            markerId: const MarkerId('delivery_rider'),
            position: riderPos,
            icon: riderIcon,
            infoWindow: const InfoWindow(
              title: "Delivery Partner",
              snippet: "On the way",
            ),
          ),
        );

        // 3. Delivery Marker (Icons.location_on)
        _markers.add(
          Marker(
            markerId: const MarkerId('delivery_destination'),
            position: _deliveryLocation,
            icon: deliveryIcon,
            infoWindow: const InfoWindow(
              title: "Delivery Address",
              snippet: "Your Location",
            ),
          ),
        );

        // Initial straight fallback polyline
        if (_polylines.isEmpty) {
          _polylines.add(
            Polyline(
              polylineId: const PolylineId('fallback_route'),
              points: [_storeLocation, _deliveryLocation],
              color: AppColors.pink,
              width: 5,
            ),
          );
        }
      });
    } catch (e) {
      debugPrint("Error setting up custom markers: $e");
    }
  }

  Future<void> _fetchDirectionsRoute() async {
    try {
      final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${_storeLocation.latitude},${_storeLocation.longitude}&"
        "destination=${_deliveryLocation.latitude},${_deliveryLocation.longitude}&"
        "mode=driving&key=$_googleApiKey",
      );

      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          final polylinePointsStr = route['overview_polyline']['points'];
          List<LatLng> polylineCoordinates = _decodePolyline(polylinePointsStr);

          if (mounted && polylineCoordinates.isNotEmpty) {
            await _setupMarkers(routePoints: polylineCoordinates);
            if (!mounted) return;

            setState(() {
              _polylines.clear();
              _polylines.add(
                Polyline(
                  polylineId: const PolylineId('real_road_route'),
                  points: polylineCoordinates,
                  color: AppColors.pink,
                  width: 5,
                ),
              );
              _isLoadingRoute = false;
            });
            _fitMapBounds();
            return;
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching directions route: $e");
    }

    if (mounted) {
      setState(() {
        _isLoadingRoute = false;
      });
      _fitMapBounds();
    }
  }

  void _fitMapBounds() {
    if (_mapController == null) return;

    double minLat = mathMin(_storeLocation.latitude, _deliveryLocation.latitude);
    double maxLat = mathMax(_storeLocation.latitude, _deliveryLocation.latitude);
    double minLng = mathMin(_storeLocation.longitude, _deliveryLocation.longitude);
    double maxLng = mathMax(_storeLocation.longitude, _deliveryLocation.longitude);

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat - 0.005, minLng - 0.005),
      northeast: LatLng(maxLat + 0.005, maxLng + 0.005),
    );

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50),
    );
  }

  double mathMin(double a, double b) => a < b ? a : b;
  double mathMax(double a, double b) => a > b ? a : b;

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      poly.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return poly;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  (_storeLocation.latitude + _deliveryLocation.latitude) / 2,
                  (_storeLocation.longitude + _deliveryLocation.longitude) / 2,
                ),
                zoom: 13,
              ),
              markers: _markers,
              polylines: _polylines,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              mapToolbarEnabled: false,
              onMapCreated: (controller) {
                _mapController = controller;
                _fitMapBounds();
              },
            ),

            // Top Badge
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.92),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "Store → Delivery Route",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_isLoadingRoute)
              Positioned(
                right: 14,
                top: 14,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.pink,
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
