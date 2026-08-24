import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/components/round_button.dart';
import 'package:vezzie_ecom/src/Resource/components/real_order_tracking_map_widget.dart';
import 'package:vezzie_ecom/src/module/detail_address/model/address_list_model.dart';
import 'package:vezzie_ecom/src/module/controller/bottom_nav_controller.dart';

class OrderConfirmScreen extends StatefulWidget {
  const OrderConfirmScreen({
    super.key,
    required this.address,
    required this.totalAmount,
  });

  final String totalAmount;
  final Address address;

  @override
  State<OrderConfirmScreen> createState() => _OrderConfirmScreenState();
}

class _OrderConfirmScreenState extends State<OrderConfirmScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          "Order Confirmation",
          textAlign: TextAlign.center,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            /// Order Success Message
            _buildOrderSuccessMessage(),

            /// Real Google Map Route (Store to Delivery Lat/Lng)
            RealOrderTrackingMapWidget(
              deliveryLat: widget.address.lat,
              deliveryLng: widget.address.lng,
              height: 250,
            ),

            const SizedBox(height: 12),

            /// Thank You Text
            _buildThankYouText(),

            /// Delivery Address Card
            _buildAddressCard(),

            /// Total Amount Card
            _buildTotalAmountCard(),

            /// Home Button
            _buildHomeButton(),
          ],
        ),
      ),
    );
  }

  /// Navigate to Dashboard (Home Screen)
  void _navigateToDashboard() {
    final bottomNav = context.read<BottomNavController>();
    bottomNav.goHome();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  /// Order Success Message Widget
  Widget _buildOrderSuccessMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: AppColors.pink,
            size: 26,
          ),
          SizedBox(width: 8),
          Text(
            "Your Order has been Placed!",
            style: TextStyle(
              color: AppColors.pink,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
        ],
      ),
    );
  }

  /// Thank You Text
  Widget _buildThankYouText() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text(
        "Thank you for shopping with Vezzie.\n"
        "A confirmation will be sent to your mobile number.",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.blackColor,
          fontWeight: FontWeight.w500,
          fontSize: 15,
        ),
      ),
    );
  }

  /// Delivery Address Card
  Widget _buildAddressCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            const Text(
              "Delivery Address",
              style: TextStyle(
                fontSize: 17,
                color: AppColors.dividerColour,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Divider(thickness: 1, color: Colors.grey),

            /// Address Details
            Text(
              widget.address.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.blackColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "${widget.address.addressLineOne}, ${widget.address.addressLineTwo},\n"
              "${widget.address.city}, ${widget.address.state} - ${widget.address.pinCode}",
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              "Mob: ${widget.address.mobile}",
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  /// Total Amount Card
  Widget _buildTotalAmountCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.5)),
      ),
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Total Amount",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            Text(
              "₹ ${widget.totalAmount}",
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  /// Home Button
  Widget _buildHomeButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: RoundButton(
          title: "Go to Home",
          transparentButton: false,
          onPress: _navigateToDashboard,
        ),
      ),
    );
  }
}
