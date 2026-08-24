import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Data/local data/prefrence.dart';
import 'package:vezzie_ecom/src/Resource/components/location_permission_dialog.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';
import 'package:vezzie_ecom/src/module/controller/home_controller.dart';
import 'package:vezzie_ecom/src/module/detail_address/model/address_list_model.dart';
import 'package:vezzie_ecom/src/module/detail_address/list_of_address.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/Loader/common_loader.dart';
import 'package:vezzie_ecom/src/Resource/components/app_bar_with_search.dart';
import 'bottom_navigation_bar.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Request notification permission on dashboard load
      await Permission.notification.request();

      // Run location integration workflow
      await _runLocationIntegrationWorkflow();
    });
  }

  Future<void> _runLocationIntegrationWorkflow() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      while (mounted) {
        // 1. Check if user already set an active location in local storage (Pref)
        double? activeLat = await Pref.getLatitude();
        double? activeLng = await Pref.getLongitude();

        if (activeLat != null &&
            activeLng != null &&
            activeLat != 0.0 &&
            activeLng != 0.0) {
          // Fetch app settings using saved active coordinates
          await context.read<HomeController>().getAppSetting(
                lat: activeLat,
                lng: activeLng,
              );
          if (!mounted) break;
          break; // Exit loop, active location loaded!
        }

        final addressCtrl = context.read<AddressController>();

        // 2. Initialize addresses (fetches if logged in)
        await addressCtrl.init();
        if (!mounted) break;

        // 3. Are there saved addresses?
        if (addressCtrl.isLoggedIn && addressCtrl.addresses.isNotEmpty) {
          // Yes, saved addresses exist. Select first/default address
          final Address firstAddress =
              addressCtrl.selectedAddress ?? addressCtrl.addresses.first;

          // Do lat/lng coordinates exist?
          if (firstAddress.lat != null && firstAddress.lng != null) {
            // Set coordinates as Active Location in Pref
            await Pref.setLatitude(firstAddress.lat!);
            await Pref.setLongitude(firstAddress.lng!);
            if (!mounted) break;

            // Call Settings View with active coordinates
            await context.read<HomeController>().getAppSetting(
                  lat: firstAddress.lat!,
                  lng: firstAddress.lng!,
                );
            if (!mounted) break;

            break; // Exit loop!
          } else {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
              // Missing coordinates! Show Popup to update location
              await _showUpdateLocationDialog(context, firstAddress);
              if (!mounted) break;
              // Loop again to verify update
              continue;
            } else {
              break;
            }
          }
        } else {
          // No active location in Pref and no saved addresses. Show LocationPermissionDialog
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
          if (mounted) {
            final result = await LocationPermissionDialog.show(context);
            if (!mounted) break;
            if (result == false) {
              // Manual selection chosen. Open AddressList
              if (mounted) {
                await Future.delayed(Duration.zero);
                if (mounted) {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddressList()),
                  );
                }
              }
            }
            if (!mounted) break;
            continue; // Re-verify in the loop
          } else {
            break;
          }
        }

        // Small delay to prevent tight loop CPU spikes
      }
    } catch (e) {
      debugPrint("⚠️ [Dashboard] Error in location workflow: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<bool?> _showUpdateLocationDialog(
      BuildContext context, Address address) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text("Update Address Location"),
          content: Text(
              "Your saved address '${address.name}' is missing map coordinates. Please update it to verify delivery."),
          actions: [
            TextButton(
              child: const Text(
                "Update Location",
                style: TextStyle(
                  color: AppColors.buttonColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                bool success = await _pickCoordinatesAndSave(address);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(success);
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> _pickCoordinatesAndSave(Address address) async {
    try {
      // Request location permission
      PermissionStatus status = await Permission.locationWhenInUse.request();
      if (status.isGranted) {
        if (mounted) {
          setState(() {
            _isLoading = true;
          });
        }

        // Fetch current GPS position
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        if (!mounted) return false;

        // Update the address on the backend
        await context.read<AddressController>().updateAddressCoordinates(
              address.id,
              position.latitude,
              position.longitude,
            );

        // Set as active coordinates
        await Pref.setLatitude(position.latitude);
        await Pref.setLongitude(position.longitude);

        if (!mounted) return false;

        // Fetch app settings using these coordinates
        await context.read<HomeController>().getAppSetting(
              lat: position.latitude,
              lng: position.longitude,
            );
        return true;
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    "Permission denied. Could not update address coordinates.")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error updating coordinates: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        appBar: CustomAppBarWithSearch(),
        body: CommonLoader(size: 150),
      );
    }

    return const Scaffold(
      bottomNavigationBar: BottomNavigation(),
    );
  }
}
