import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/product/model/product_list_model.dart';

class ProductBasicInfo extends StatelessWidget {
  final Product product;
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onInc;
  final VoidCallback onDec;

  const ProductBasicInfo({
    super.key,
    required this.product,
    required this.count,
    required this.onAdd,
    required this.onInc,
    required this.onDec,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// PRODUCT NAME
        Text(
          product.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        /// UNIT
        Text(
          product.unit,
          style: const TextStyle(
            color: AppColors.commonTextColor,
          ),
        ),

        const SizedBox(height: 8),

        /// PRICE + DISCOUNT + CART
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// PRICE
            Text(
              "₹ ${product.price}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(width: 8),

            /// ACTUAL PRICE
            Text(
              "₹ ${product.actualPrice}",
              style: const TextStyle(
                fontSize: 14,
                decoration: TextDecoration.lineThrough,
                color: Colors.black54,
              ),
            ),

            const SizedBox(width: 8),

            /// DISCOUNT BADGE
            if (product.percentage > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF1B69), Color(0xFF520098)],
                  ),
                ),
                child: Text(
                  "${product.percentage.toStringAsFixed(0)}%",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const Spacer(),

            /// ADD TO CART
            _cartCounter(),
          ],
        ),
      ],
    );
  }

  Widget _cartCounter() {
    return Container(
      decoration: BoxDecoration(
        color: count > 0 ? AppColors.pink : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.pink),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0)
            InkWell(
              onTap: onDec,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.remove, size: 16, color: Colors.white),
              ),
            ),
          InkWell(
            onTap: count == 0 ? onAdd : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                count == 0 ? "Add" : "$count",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: count == 0 ? AppColors.pink : Colors.white,
                ),
              ),
            ),
          ),
          if (count > 0)
            InkWell(
              onTap: onInc,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.add, size: 16, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
