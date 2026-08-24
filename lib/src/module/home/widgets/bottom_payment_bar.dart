import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/detail_address/detail_address_form_screen.dart';
import 'package:vezzie_ecom/src/module/detail_address/list_of_address.dart';
import 'package:vezzie_ecom/src/module/controller/address_controller.dart';

import 'package:vezzie_ecom/src/module/controller/home_controller.dart';

class BottomPaymentBar extends StatelessWidget {
  final double totalAmount;
  final VoidCallback onContinue;

  const BottomPaymentBar({
    super.key,
    required this.totalAmount,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AddressController>(
      builder: (_, controller, __) {
        final address = controller.selectedAddress;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
            ),
            border: Border(
              top: BorderSide(
                color: AppColors.commonTextColor.withValues(alpha: .25),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// ================= ADDRESS BAR =================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: address == null
                          ? _noAddress(context)
                          : _addressView(address),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddressList(),
                          ),
                        );
                      },
                      child: const Text(
                        "Change Address",
                        style: TextStyle(
                          color: AppColors.pink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Divider(
                  color: AppColors.commonTextColor.withOpacity(.2),
                ),

                /// ================= TOTAL + BUTTON =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _totalView(),
                    _continueButton(context, controller),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                                   WIDGETS                                  */
  /* -------------------------------------------------------------------------- */

  Widget _addressView(address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Home",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.blackColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "${address.addressLineOne}, ${address.city}",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.commonTextColor,
          ),
        ),
      ],
    );
  }

  Widget _noAddress(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailAddressScreenForm(
              mobileNumber: "",
              forUpdate: true,
              addNewAddress: true,
            ),
          ),
        );
      },
      child: const Text(
        "No Address Found\nAdd New Address",
        style: TextStyle(
          color: AppColors.pink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _totalView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "Total",
          style: TextStyle(
            fontSize: 12,
            color: AppColors.commonTextColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "₹ ${totalAmount.toStringAsFixed(0)}",
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.blackColor,
          ),
        ),
      ],
    );
  }

  Widget _continueButton(BuildContext context, AddressController controller) {
    final bool hasAddress = controller.selectedAddress != null;
    final isDelivery =
        context.watch<HomeController>().appSetting?.isDelivery ?? true;

    return SizedBox(
      height: 42,
      child: ElevatedButton(
        onPressed: !isDelivery
            ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        "We do not deliver to this location yet. Please select another address."),
                  ),
                );
              }
            : () {
                if (!hasAddress) {
                  // 🔥 NO ADDRESS → GO TO ADDRESS LIST
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddressList(),
                    ),
                  );
                } else {
                  // 🔥 ADDRESS PRESENT → CONTINUE PAYMENT
                  onContinue();
                }
              },
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: !isDelivery ? Colors.grey : AppColors.pink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 28),
        ),
        child: Text(
          hasAddress ? "CONTINUE TO PAYMENT" : "ADD ADDRESS",
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: .4,
          ),
        ),
      ),
    );
  }
}
