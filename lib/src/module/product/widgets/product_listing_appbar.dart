import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

class ProductListingAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onCart;

  const ProductListingAppBar({
    super.key,
    required this.onBack,
    required this.onShare,
    required this.onCart,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.buttonColor,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: onBack,
      ),
      centerTitle: true,
      title: const SizedBox(),
      actions: [
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: onShare,
        ),
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
          onPressed: onCart,
        ),
      ],
    );
  }
}
