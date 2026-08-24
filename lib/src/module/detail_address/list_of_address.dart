import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/controller/home_controller.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'add_edit_address_screen.dart';
import 'select_from_map_screen.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';

class AddressList extends StatefulWidget {
  const AddressList({super.key, this.totalAmount = ""});
  final String totalAmount;

  @override
  State<AddressList> createState() => _AddressListState();
}

class _AddressListState extends State<AddressList> {
  String _currentGpsAddress = "Fetching location...";
  bool _isFetchingGps = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final addressCtrl = context.read<AddressController>();
      if (!addressCtrl.isLoading && !addressCtrl.isLoggedIn) {
        addressCtrl.init();
      }
      _fetchDeviceLocationQuietly();
    });
  }

  Future<void> _fetchDeviceLocationQuietly() async {
    try {
      // 1. Read stored location name from local storage first
      String storedName = await Pref.getLocationName();
      if (storedName.isNotEmpty && mounted) {
        setState(() {
          _currentGpsAddress = storedName;
        });
      }

      // 2. Fetch live GPS address if permission & service enabled
      bool hasPermission = await Permission.locationWhenInUse.isGranted;
      bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (hasPermission && isGpsEnabled) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 4),
        );
        String liveAddress =
            await _getGeoAddress(position.latitude, position.longitude);
        if (mounted && liveAddress.isNotEmpty) {
          setState(() {
            _currentGpsAddress = liveAddress;
          });
        }
      }
    } catch (_) {}
  }

  Future<String> _getGeoAddress(double lat, double lng) async {
    try {
      final url = Uri.parse(
          "https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1");
      final response = await http.get(url, headers: {
        "User-Agent": "VezzieEcomApp/1.0"
      }).timeout(const Duration(seconds: 4));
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
          if (suburb.isNotEmpty && city.isNotEmpty) {
            return "$suburb, $city";
          } else if (city.isNotEmpty) {
            return city;
          } else if (data['display_name'] != null) {
            final parts = data['display_name'].split(',');
            if (parts.length >= 2) {
              return "${parts[0].trim()}, ${parts[1].trim()}";
            }
            return parts[0].trim();
          }
        }
      }
    } catch (e) {
      debugPrint("Geocoding error: $e");
    }
    return "Bikaner, Rajasthan";
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isFetchingGps = true;
    });

    try {
      PermissionStatus status = await Permission.locationWhenInUse.request();
      if (status.isGranted) {
        bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!isServiceEnabled) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Please enable device location settings.")),
          );
          await Geolocator.openLocationSettings();
          return;
        }

        Position position;
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 5),
          );
        } catch (e) {
          debugPrint(
              "GPS position fetch timed out or failed: $e. Falling back to default Bikaner coords.");
          position = Position(
            latitude: 28.0229,
            longitude: 73.3119,
            timestamp: DateTime.now(),
            accuracy: 0.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        }

        // Fetch location name dynamically
        String locationName =
            await _getGeoAddress(position.latitude, position.longitude);

        // Update display
        if (mounted) {
          setState(() {
            _currentGpsAddress = locationName;
          });
        }

        // Set as active coordinates in Pref
        await Pref.setLatitude(position.latitude);
        await Pref.setLongitude(position.longitude);
        await Pref.setLocationName(locationName);

        if (!mounted) return;

        // Deselect saved address selection to fallback to current location name
        final addressCtrl = context.read<AddressController>();
        addressCtrl.deselectAddress();

        // Fetch settings with new coordinates
        await context.read<HomeController>().getAppSetting(
              lat: position.latitude,
              lng: position.longitude,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    "Location set to current GPS coordinates successfully!")),
          );
        }

        // Return to previous screen (Dashboard/Home) immediately
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      debugPrint("Error using current location: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingGps = false;
        });
      }
    }
  }

  Future<void> _deliverToThisLocation() async {
    final addressCtrl = context.read<AddressController>();
    final selected = addressCtrl.selectedAddress;

    if (selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please select an address or use current location.")),
      );
      return;
    }

    double selectedLat;
    double selectedLng;

    if (selected.lat != null && selected.lng != null) {
      // Address already has coordinates saved. Use them directly!
      selectedLat = selected.lat!;
      selectedLng = selected.lng!;
    } else {
      // Missing coordinates for selected address. Request current GPS coordinates and update it.
      setState(() {
        _isFetchingGps = true;
      });

      try {
        PermissionStatus status = await Permission.locationWhenInUse.request();
        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    "Location permission is required to set coordinates for this address.")),
          );
          return;
        }

        Position position;
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 5),
          );
        } catch (e) {
          debugPrint(
              "GPS position fetch timed out or failed: $e. Falling back to default Bikaner coords.");
          position = Position(
            latitude: 28.0229,
            longitude: 73.3119,
            timestamp: DateTime.now(),
            accuracy: 0.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        }

        selectedLat = position.latitude;
        selectedLng = position.longitude;

        // Update backend address coordinates
        await addressCtrl.updateAddressCoordinates(
            selected.id, selectedLat, selectedLng);
      } catch (e) {
        debugPrint("Error fetching GPS coordinates: $e");
        return;
      } finally {
        setState(() {
          _isFetchingGps = false;
        });
      }
    }

    // Save active coordinates locally in Pref
    await Pref.setLatitude(selectedLat);
    await Pref.setLongitude(selectedLng);

    // Call settings view update
    await context
        .read<HomeController>()
        .getAppSetting(lat: selectedLat, lng: selectedLng);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressCtrl = context.watch<AddressController>();
    final cart = context.watch<CartController>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: PreferredSize(
        preferredSize:
            Size.fromHeight(56.0 + MediaQuery.paddingOf(context).top),
        child: _buildCustomAppBar(context, cart.cartItems.length),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            // --- MAIN LIST CONTENT ---
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // 🔹 USE CURRENT LOCATION BANNER
                  _buildUseCurrentLocationCard(),

                  // 🔹 SAVED ADDRESSES SECTION
                  _buildSavedAddressesSection(addressCtrl),

                  // 🔹 EXTRA UTILITIES ROW (ADD NEW ADDRESS)
                  _buildUtilityOptions(),

                  const SizedBox(height: 16),
                ],
              ),
            ),

            // --- BOTTOM ACTION BUTTON ---
            _buildBottomDeliverButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(BuildContext context, int cartCount) {
    return Container(
      color: AppColors.buttonColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: SizedBox(
            height: 32,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                const Text(
                  "Select delivery location",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUseCurrentLocationCard() {
    return InkWell(
      onTap: _isFetchingGps ? null : _useCurrentLocation,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.buttonColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.my_location,
                color: AppColors.buttonColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Use current location",
                    style: TextStyle(
                      color: AppColors.buttonColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isFetchingGps ? "Locating you..." : _currentGpsAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            _isFetchingGps
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.buttonColor,
                    ),
                  )
                : const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedAddressesSection(AddressController ctrl) {
    if (ctrl.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: CommonLoader(size: 150),
      );
    }

    if (!ctrl.isLoggedIn) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Text(
          "Login to view your saved addresses.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Text(
            "Your saved addresses",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E2E2E),
            ),
          ),
        ),
        if (ctrl.addresses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              "No saved addresses yet.",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
        ...List.generate(ctrl.addresses.length, (index) {
          final addr = ctrl.addresses[index];
          final isSelected = addr.isSelected;

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
              ],
            ),
            child: Material(
              color: isSelected
                  ? AppColors.buttonColor.withOpacity(0.04)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.buttonColor : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  onTap: () => ctrl.selectAddress(index),
                  leading: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.buttonColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.home,
                          color: AppColors.buttonColor,
                          size: 20,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(height: 4),
                        const Text(
                          "You're here",
                          style: TextStyle(
                            color: AppColors.buttonColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  title: Text(
                    addr.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${addr.addressLineOne}, ${addr.addressLineTwo}",
                          style: TextStyle(
                              color: Colors.grey.shade700, fontSize: 12),
                        ),
                        Text(
                          "${addr.city}, ${addr.state} - ${addr.pinCode}",
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Phone number: ${addr.mobile}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddEditAddressScreen(address: addr),
                          ),
                        ).then((_) => ctrl.fetchAddresses());
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context, ctrl, addr);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined,
                                color: AppColors.buttonColor, size: 20),
                            const SizedBox(width: 10),
                            const Text(
                              'Edit',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                color: Colors.red.shade400, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'Delete',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.red.shade400),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, AddressController ctrl, dynamic addr) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Delete Address",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          "Are you sure you want to delete \"${addr.name}\"?",
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ctrl.deleteAddress(addr.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Address deleted successfully")),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              "Delete",
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityOptions() {
    final addressCtrl = context.watch<AddressController>();

    return Column(
      children: [
        // Select location from Map
        _utilityRow(
          icon: Icons.map_outlined,
          iconColor: AppColors.buttonColor,
          title: "Select location from Map",
          onTap: () async {
            final result = await Navigator.push<MapLocationResult>(
              context,
              MaterialPageRoute(
                builder: (_) => const SelectFromMapScreen(),
              ),
            );

            if (result != null && mounted) {
              // Save to local storage (Pref)
              await Pref.setLatitude(result.latitude);
              await Pref.setLongitude(result.longitude);

              String locationName = result.addressLine1.isNotEmpty
                  ? (result.city.isNotEmpty
                      ? "${result.addressLine1}, ${result.city}"
                      : result.addressLine1)
                  : result.fullFormattedAddress;
              await Pref.setLocationName(locationName);

              if (!mounted) return;

              // Deselect saved address selection
              final addressCtrl = context.read<AddressController>();
              addressCtrl.deselectAddress();

              // Call Home API with new active coordinates
              await context.read<HomeController>().getAppSetting(
                    lat: result.latitude,
                    lng: result.longitude,
                  );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Location selected from map successfully! ✓"),
                  ),
                );
                // Return back to Home screen
                Navigator.pop(context);
              }
            }
          },
        ),

        // Add new address (only when logged in)
        if (addressCtrl.isLoggedIn)
          _utilityRow(
            icon: Icons.add_circle_outline,
            iconColor: Colors.green,
            title: "Add new address",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditAddressScreen(),
                ),
              ).then((_) {
                context.read<AddressController>().fetchAddresses();
              });
            },
          ),
      ],
    );
  }

  Widget _utilityRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: iconColor, size: 24),
          title: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          trailing:
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ),
      ),
    );
  }

  Widget _buildBottomDeliverButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 4, offset: Offset(0, -1)),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: _isFetchingGps ? null : _deliverToThisLocation,
          icon: _isFetchingGps
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.location_on, color: Colors.white, size: 18),
          label: Text(
            _isFetchingGps ? "Locating..." : "Deliver to this location",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
