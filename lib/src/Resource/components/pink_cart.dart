import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import '../color/colors.dart';

class PinkCart extends StatelessWidget {
  final VoidCallback? onTap;
  const PinkCart({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartController>(
      builder: (_, cart, __) {
        if (!cart.hasItems) return const SizedBox();

        final int productCount = cart.cartItems.length;

        return GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: AppColors.pink,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // LEFT TEXT
                  Text(
                    "$productCount Items • ₹${cart.totalAmount}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),

                  // RIGHT ACTION
                  Row(
                    children: const [
                      Icon(
                        Icons.shopping_cart_checkout,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 6),
                      Text(
                        "View Cart",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
