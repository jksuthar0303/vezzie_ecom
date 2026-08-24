import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

class AmountRow extends StatelessWidget {
  final String title;
  final bool isPink;
  final bool showBigText;
  final bool showSavedText;
  final String savedAmount;
  final String fakeAmount;
  final String originalAmount;

  const AmountRow({
    super.key,
    required this.title,
    required this.fakeAmount,
    required this.originalAmount,
    this.isPink = false,
    this.showBigText = false,
    this.showSavedText = false,
    this.savedAmount = "",
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = isPink ? AppColors.pink : AppColors.blackColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TITLE
              Expanded(
                flex: 3,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: showBigText ? 16 : 13,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              /// AMOUNTS
              Expanded(
                flex: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (fakeAmount.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          "₹ $fakeAmount",
                          style: const TextStyle(
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    Text(
                      "₹ $originalAmount",
                      style: TextStyle(
                        fontSize: showBigText ? 16 : 14,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          /// SAVED TEXT
          if (showSavedText)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "You saved ₹ $savedAmount",
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.pink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
