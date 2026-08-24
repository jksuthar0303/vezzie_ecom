import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/module/home/widgets/cart_qty_button.dart';
import 'package:vezzie_ecom/src/module/product/model/product_list_model.dart';
import 'package:vezzie_ecom/src/module/product/product_detail_screen.dart';

class CartListItem extends StatelessWidget {
  final dynamic item;

  const CartListItem({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final Product productModel = Product.fromJson(item['product']);
    final productId = productModel.id;
    final int qty = cart.qtyOf(productId);

    final double price = productModel.price.toDouble();
    final double actualPrice = productModel.actualPrice.toDouble();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Product Image
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    productData: productModel,
                    productCatogeryID: productModel.category,
                  ),
                ),
              );
            },
            child: CachedNetworkImage(
              imageUrl: productModel.images[0],
              width: 60,
              height: 60,
              fit: BoxFit.contain,
              errorWidget: (_, __, ___) => const Icon(
                Icons.error,
                color: AppColors.buttonColor,
              ),
            ),
          ),

          const SizedBox(width: 12),

          /// Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productModel.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  productModel.unit,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),

          /// Qty + Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CartQtyButton(
                qty: qty,
                onAdd: () => cart.addToCart(productId),
                onRemove: () => cart.removeFromCart(productId),
              ),

              const SizedBox(height: 6),

              /// Price Section (Like Figma)
              Row(
                children: [
                  Text(
                    "₹${price.toInt()}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "₹${actualPrice.toInt()}",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.pink,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
