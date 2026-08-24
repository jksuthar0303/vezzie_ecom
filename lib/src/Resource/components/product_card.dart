import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Utils/auth_guard.dart';
import 'package:vezzie_ecom/src/module/controller/cart_controller.dart';
import 'package:vezzie_ecom/src/module/product/model/product_list_model.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  /// Helper to calculate unit price rate (e.g. ₹48.4/kg)
  String? _calculatePerUnitRate() {
    try {
      final unitStr = widget.product.unit.toLowerCase().trim();
      if (unitStr.contains('kg')) {
        final val =
            double.tryParse(unitStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 1;
        if (val > 0) {
          final rate = widget.product.price / val;
          return "₹${rate.toStringAsFixed(rate.truncateToDouble() == rate ? 0 : 1)}/kg";
        }
      } else if (unitStr.contains('gm') || unitStr.contains('g')) {
        final val =
            double.tryParse(unitStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 1000;
        if (val > 0) {
          final rate = (widget.product.price / val) * 1000;
          return "₹${rate.toStringAsFixed(rate.truncateToDouble() == rate ? 0 : 1)}/kg";
        }
      } else if (unitStr.contains('l') ||
          unitStr.contains('liter') ||
          unitStr.contains('litre')) {
        final val =
            double.tryParse(unitStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 1;
        if (val > 0) {
          final rate = widget.product.price / val;
          return "₹${rate.toStringAsFixed(rate.truncateToDouble() == rate ? 0 : 1)}/l";
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final int qty = cart.qtyOf(widget.product.id);
    final perUnitRate = _calculatePerUnitRate();
    final double pct = widget.product.percentage is num
        ? widget.product.percentage.toDouble()
        : 0.0;

    return Container(
      width: 155,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 1. IMAGE CONTAINER STACK (EXPANDED TO FILL ALL REMAINING TOP HEIGHT)
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: const Color(0xFFF8F8F8),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: widget.product.images.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: widget.product.images.first,
                              fit: BoxFit.contain,
                              errorWidget: (_, __, ___) => const Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.grey,
                              ),
                            )
                          : const Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.grey,
                            ),
                    ),
                  ),

                  /// Top Left Badge (Discount % OFF)
                  if (pct > 0)
                    Positioned(
                      top: 5,
                      left: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0FE),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "${pct.toStringAsFixed(0)}% OFF",
                          style: const TextStyle(
                            color: Color(0xFF1E56A0),
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),



                  /// Bottom Right Green Veg Indicator Symbol
                  Positioned(
                    bottom: 5,
                    right: 5,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2.5),
                        border: Border.all(
                            color: const Color(0xFF0C831F), width: 1.1),
                      ),
                      child: Center(
                        child: Container(
                          width: 4.5,
                          height: 4.5,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0C831F),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// 2. DETAILS SECTION
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// WEIGHT / UNIT & ADD BUTTON ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          widget.product.unit.isNotEmpty
                              ? widget.product.unit
                              : "1 unit",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildAddButton(cart, qty),
                    ],
                  ),

                  const SizedBox(height: 2),

                  /// PER UNIT RATE (If present)
                  if (perUnitRate != null)
                    Text(
                      perUnitRate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                  /// MAIN PRICE & MRP ROW
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        "₹${widget.product.price}",
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                      if (widget.product.actualPrice >
                          widget.product.price) ...[
                        const SizedBox(width: 4),
                        Text(
                          "₹${widget.product.actualPrice}",
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Colors.grey.shade500,
                            decoration: TextDecoration.lineThrough,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 3),

                  /// PRODUCT NAME / TITLE
                  Text(
                    widget.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(CartController cart, int qty) {
    const primaryColor = AppColors.pink;

    if (qty == 0) {
      return InkWell(
        onTap: () async {
          final isAuth = await checkAuthAndProceed(context);
          if (!isAuth) return;
          cart.addToCart(widget.product.id);
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: primaryColor, width: 1.2),
          ),
          child: const Text(
            "ADD",
            style: TextStyle(
              color: primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
    }

    return Container(
      height: 26,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () async {
              final isAuth = await checkAuthAndProceed(context);
              if (!isAuth) return;
              cart.removeFromCart(widget.product.id);
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Icon(Icons.remove, size: 14, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              "$qty",
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          InkWell(
            onTap: () async {
              final isAuth = await checkAuthAndProceed(context);
              if (!isAuth) return;
              cart.addToCart(widget.product.id);
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Icon(Icons.add, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
