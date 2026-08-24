import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vezzie_ecom/src/Resource/components/app_bar_with_search.dart';
import 'package:vezzie_ecom/src/Resource/components/round_button.dart';
import 'package:vezzie_ecom/src/Resource/images/app_images.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

import 'package:vezzie_ecom/src/module/controller/payment_controller.dart';
import '../detail_address/model/address_list_model.dart';
import 'order_confirm_screen.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.address,
  });

  final String totalAmount;
  final Address address;

  @override
  Widget build(BuildContext context) {
    final payment = context.watch<PaymentController>();

    ///  SET BASE AMOUNT ONCE
    WidgetsBinding.instance.addPostFrameCallback((_) {
      payment.setBaseAmount(double.parse(totalAmount));
    });

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: const CustomAppBarWithSearch(
          title: "Choose Payment Method",
          showBackButton: true,
          height: 60,
          topPadding: 5,
        ),

        /// BODY
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _totalAmount(payment),
              const Divider(thickness: 1),
              Image.asset(AppImages.upiImage),
              _acceptanceCard(),
              _tipSection(payment),
              const SizedBox(height: 20),
            ],
          ),
        ),

        /// BOTTOM BAR
        bottomNavigationBar: SizedBox(
          height: 90,
          child: _bottomBar(context, payment),
        ),
      ),
    );
  }

  /* ---------------- UI ---------------- */

  Widget _totalAmount(PaymentController payment) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Total amount Payable:",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        Text(
          "₹${payment.totalPayable.toInt()}",
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ],
    );
  }

  Widget _acceptanceCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        "You can pay online by scanning QR with delivery partner.",
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _tipSection(PaymentController payment) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              "Delivery Partner Tip",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [10, 20, 30].map((amount) {
                return Padding(
                  padding: const EdgeInsets.all(6),
                  child: InkWell(
                    onTap: () => payment.selectTip(amount),
                    child: TipAmountCard(
                      amount: amount,
                      isSelected: payment.selectedTip == amount,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context, PaymentController payment) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// LEFT SIDE
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "To Pay",
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                "₹${payment.totalPayable.toInt()}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          /// PAY BUTTON
          SizedBox(
            width: 170,
            child: RoundButton(
              title: "Pay by Cash/UPI",
              pinkButton: true,
              loading: payment.loading,
              disabled: payment.loading,
              height: 44,
              onPress: () {
                payment.placeOrder(
                  context: context,
                  addressId: address.id,
                  onSuccess: (total) {
                    payment.reset();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderConfirmScreen(
                          address: address,
                          totalAmount: total,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- TIP CARD ---------------- */

class TipAmountCard extends StatelessWidget {
  final int amount;
  final bool isSelected;

  const TipAmountCard({
    super.key,
    required this.amount,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? Colors.transparent : AppColors.commonTextColor,
        ),
        borderRadius: BorderRadius.circular(10),
        color: isSelected
            ? AppColors.buttonColor.withOpacity(.7)
            : AppColors.whileColor,
      ),
      padding: const EdgeInsets.all(8),
      child: Text(
        '$amount Rs',
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.dividerColour,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
