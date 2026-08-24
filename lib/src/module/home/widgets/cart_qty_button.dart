import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

class CartQtyButton extends StatelessWidget {
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const CartQtyButton({
    super.key,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: qty > 0 ? AppColors.pink : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.pink),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (qty > 0)
            InkWell(
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.remove, size: 16, color: Colors.white),
              ),
            ),
          InkWell(
            onTap: onAdd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                qty == 0 ? "Add" : "$qty",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: qty == 0 ? AppColors.pink : Colors.white,
                ),
              ),
            ),
          ),
          if (qty > 0)
            InkWell(
              onTap: onAdd,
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
