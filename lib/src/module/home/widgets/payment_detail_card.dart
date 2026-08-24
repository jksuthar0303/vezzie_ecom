import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

class PaymentDetailCard extends StatelessWidget {
  final double subTotal;
  final double deliveryFee;
  final double discount;

  const PaymentDetailCard({
    super.key,
    required this.subTotal,
    required this.deliveryFee,
    required this.discount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.commonTextColor.withOpacity(.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE
          const Text(
            "Payment Details",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.blackColor,
            ),
          ),

          const SizedBox(height: 12),

          _row(
            title: "Total of Items",
            amount: subTotal,
          ),

          const SizedBox(height: 8),

          _row(
            title: "Delivery Fee",
            amount: deliveryFee,
            highlight: true,
          ),

          if (discount > 0) ...[
            const SizedBox(height: 8),
            _row(
              title: "Coupon Discount",
              amount: -discount,
              highlight: true,
              showSavedText: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _row({
    required String title,
    required double amount,
    bool highlight = false,
    bool showSavedText = false,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: highlight ? AppColors.pink : AppColors.commonTextColor,
              ),
            ),
            Text(
              "₹ ${amount.abs().toStringAsFixed(0)}",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: highlight ? AppColors.pink : AppColors.blackColor,
              ),
            ),
          ],
        ),
        if (showSavedText)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                "You saved ₹ ${amount.abs().toStringAsFixed(0)}",
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.pink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
